// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

import "../interface/IUniswapV3Factory.sol";
import "../interface/IUniswapV3Pool.sol";
import "../interface/ISwapRouterV3.sol";
import "./TickMath.sol";
import "./SafeERC20.sol";

library SwapHelper {
    using SafeERC20 for IERC20;

    function swapEthToHotkey(
        address factoryV3,
        address router,
        address weth,
        address hotKey,
        uint24 fee,
        uint24 slippage
    ) external {
        uint256 ethBalance = address(this).balance;

        address v3Pool = IUniswapV3Factory(factoryV3).getPool(weth, hotKey, fee);
        uint32[] memory secondsAgos = new uint32[](2);
        secondsAgos[0] = 300; // 5 mins ago
        secondsAgos[1] = 0; // now
        (int56[] memory tickCumulatives, ) = IUniswapV3Pool(v3Pool).observe(secondsAgos);
        int56 tickCumulative = tickCumulatives[1] - tickCumulatives[0];
        int24 averageTick = int24(tickCumulative / 300);
        uint160 sqrtPriceX96 = TickMathV3.getSqrtRatioAtTick(averageTick);
        uint256 price = (uint256(sqrtPriceX96) * uint256(sqrtPriceX96)) / (2 ** 96);
        uint256 amountOutMin;
        if (hotKey < weth) {
            amountOutMin = (ethBalance * (2 ** 96) / price) * (10000 - slippage) / 10000;
        } else {
            amountOutMin = (ethBalance * price / (2 ** 96)) * (10000 - slippage) / 10000;
        }

        // Prepare the swap path: WETH -> Hotkey
        ISwapRouterV3.ExactInputSingleParams memory params = ISwapRouterV3.ExactInputSingleParams({
            tokenIn: weth,
            tokenOut: hotKey,
            fee: fee,
            recipient: address(this),
            amountIn: ethBalance, // All ETH balance
            amountOutMinimum: amountOutMin,
            sqrtPriceLimitX96: 0
        });

        // Execute the swap
        ISwapRouterV3(router).exactInputSingle{value: ethBalance}(params);
    }
}