// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity ^0.8.9;

import '@cryptoalgebra/integral-core/contracts/interfaces/IAlgebraPool.sol';
import '@cryptoalgebra/integral-core/contracts/libraries/TickMath.sol';

import '@cryptoalgebra/integral-periphery/contracts/libraries/TransferHelper.sol';
import '@cryptoalgebra/integral-periphery/contracts/interfaces/INonfungiblePositionManager.sol';
import '@cryptoalgebra/integral-periphery/contracts/base/LiquidityManagement.sol';


contract TestCamelot {
    address public token;
    address public hotKey;

    INonfungiblePositionManager public immutable nonfungiblePositionManager = INonfungiblePositionManager(0x368435A76B1a855D054D3CDf4c20f5E0B2bABBC8);
    uint256 public tokenId;

    constructor(
        address _token,
        address _hotKey
    ) {
        token = _token;
        hotKey = _hotKey;
    }

    /// @notice Calls the mint function defined in periphery, mints the same amount of each token.
    /// For this example we are providing 1000 token0 and 1000 token1 in liquidity
    function mintNewPosition()
        external
    {
        (address token0, address token1) = token < hotKey ? (token, hotKey) : (hotKey, token);
        // For this example, we will provide equal amounts of liquidity in both assets.
        // Providing liquidity in both assets means liquidity will be earning fees and is considered in-range.

        uint256 token0Balance = IERC20(token0).balanceOf(address(this));
        uint256 token1Balance = IERC20(token1).balanceOf(address(this));

        // Approve the position manager
        TransferHelper.safeApprove(token0, address(nonfungiblePositionManager), token0Balance);
        TransferHelper.safeApprove(token1, address(nonfungiblePositionManager), token1Balance);

        INonfungiblePositionManager.MintParams memory params =
            INonfungiblePositionManager.MintParams({
                token0: token0,
                token1: token1,
                deployer: address(this),
                tickLower: TickMath.MIN_TICK,
                tickUpper: TickMath.MAX_TICK,
                amount0Desired: token0Balance,
                amount1Desired: token1Balance,
                amount0Min: 0,
                amount1Min: 0,
                recipient: address(this),
                deadline: block.timestamp
            });

        // Note that the pool defined by token0/token1 must already be created and initialized in order to mint
        (tokenId, , , ) = nonfungiblePositionManager.mint(params);
    }

    /// @notice Collects the fees associated with provided liquidity
    /// @dev The contract must hold the erc721 token before it can collect fees
    /// @return amount0 The amount of fees collected in token0
    /// @return amount1 The amount of fees collected in token1
    function collectAllFees() external returns (uint256 amount0, uint256 amount1) {
        (address token0, address token1) = token < hotKey ? (token, hotKey) : (hotKey, token);

        // set amount0Max and amount1Max to uint256.max to collect all fees
        // alternatively can set recipient to msg.sender and avoid another transaction in `sendToOwner`
        INonfungiblePositionManager.CollectParams memory params =
            INonfungiblePositionManager.CollectParams({
                tokenId: tokenId,
                recipient: address(this),
                amount0Max: type(uint128).max,
                amount1Max: type(uint128).max
            });

        (amount0, amount1) = nonfungiblePositionManager.collect(params);

        // send collected fees to owner
        TransferHelper.safeTransfer(token0, msg.sender, amount0);
        TransferHelper.safeTransfer(token1, msg.sender, amount1);
    }
}