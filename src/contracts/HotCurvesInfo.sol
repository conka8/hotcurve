// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

import "../interface/IERC20.sol";
import "../lib/SafeERC20.sol";
import "../interface/IHotCurve.sol";
import { CurrencyLibrary, Currency } from "v4-core/src/types/Currency.sol";
import { PoolKey } from "v4-core/src/types/PoolKey.sol";
import { IHooks } from "v4-core/src/interfaces/IHooks.sol";
import { IStateView } from "v4-periphery/src/interfaces/IStateView.sol";

contract HotCurvesInfo {
    using SafeERC20 for IERC20;
    address private hotKey = 0x374Ad0440Cd5c8E1A8412C156BeeEcE108EF4bB6;
    address private constant stateview = 0xd13Dd3D6E93f276FAfc9Db9E6BB47C1180aeE0c4;

    function tokenPrice(address hotcurve) public view returns(uint256) { // public
        return IHotCurve(hotcurve).realEthLp() * (10 ** 12) / IHotCurve(hotcurve).realTokenLp();
    }

    function getRisingPercent(address hotcurve) public view returns (uint256 risingPercent, bool isRising) { // external view 
        uint256 currentTime = block.timestamp;
        uint256 time24HoursAgo = currentTime - 24 hours;
        TokenPriceData [] memory tokenPriceDatas = IHotCurve(hotcurve).getAllPrices();
        uint256 len = tokenPriceDatas.length;

        TokenPriceData memory firstPriceData24HoursAgo;
        bool found = false;

        // Find the first data with time smaller than 24 hours ago
        for (uint256 i = len; i > 0; i--) {
            TokenPriceData memory data = tokenPriceDatas[i - 1];
            if (data.time < time24HoursAgo) {
                firstPriceData24HoursAgo = data;
                found = true;
                break;
            }
        }

        uint256 lastClose = tokenPriceDatas[len - 1].close;

        if (found) {
            // Check for underflow before calculation
            if (lastClose >= firstPriceData24HoursAgo.close) {
                risingPercent = (lastClose - firstPriceData24HoursAgo.close) * 10000 / firstPriceData24HoursAgo.close;
                isRising = true;
            } else {
                risingPercent = (firstPriceData24HoursAgo.close - lastClose) * 10000 / firstPriceData24HoursAgo.close;
                isRising = false;
            }
        } else {
            uint256 firstClose = tokenPriceDatas[0].close;
            // Check for underflow before calculation
            if (lastClose >= firstClose) {
                risingPercent = (lastClose - firstClose) * 10000 / firstClose;
                isRising = true;
            } else {
                risingPercent = (firstClose - lastClose) * 10000 / firstClose;
                isRising = false;
            }
        }
    }

    function getFunBasicInfo(address hotcurve) public view returns(uint256 [10] memory, string [7] memory, address [3] memory, bool, uint256){ // external view
        uint256 [10] memory tokenDatas = [IHotCurve(hotcurve).total(), IHotCurve(hotcurve).startTimestamp(), IHotCurve(hotcurve).maxBuy(), IHotCurve(hotcurve).tokenStartPrice(), IHotCurve(hotcurve).virtualTokenLp(), IHotCurve(hotcurve).virtualEthLp(), IHotCurve(hotcurve).totalRefAmounts(), uint256(IHotCurve(hotcurve).refCount()), tokenPrice(hotcurve), IHotCurve(hotcurve).volume()];
        string [7] memory strings = [IHotCurve(hotcurve).name(), IHotCurve(hotcurve).symbol(), IHotCurve(hotcurve).website(), IHotCurve(hotcurve).twitter(), IHotCurve(hotcurve).telegram(), IHotCurve(hotcurve).discord(), IHotCurve(hotcurve).info()];
        address [3] memory addresses = [hotcurve, IHotCurve(hotcurve).token(), IHotCurve(hotcurve).creator()];
        return ((tokenDatas), (strings), (addresses), IHotCurve(hotcurve).lpCreated(), IHotCurve(hotcurve).featuredTime());
    }

    function getAllPrices(address hotcurve) public view returns(TokenPriceData [] memory){ // external view
        return IHotCurve(hotcurve).getAllPrices();
    }

    function getAccumFee(address hotcurve) public view returns(uint256 accumFee) {
        if (IHotCurve(hotcurve).lpCreated() == false) {
            return 0;
        }
        
        (address token0, address token1) = IHotCurve(hotcurve).token() < hotKey ? (IHotCurve(hotcurve).token(), hotKey) : (hotKey, IHotCurve(hotcurve).token());
        PoolKey memory pool = PoolKey({
            currency0: Currency.wrap(token0),
            currency1: Currency.wrap(token1),
            fee: 10000,
            tickSpacing: 200,
            hooks: IHooks(IHotCurve(hotcurve).hook())
        });

        // Get current Price(hotkey/token)
        (uint160 sqrtPriceX96, , , ) = IStateView(stateview).getSlot0(pool.toId());
        uint256 price = (uint256(sqrtPriceX96) * uint256(sqrtPriceX96)) / (2**96);

        uint256 accumFeeInHotKey;
        if (hotKey < IHotCurve(hotcurve).token()) {
            accumFeeInHotKey = IHotCurve(hotcurve).accumHotKeyFee() + (IHotCurve(hotcurve).accumTokenFee() * (2**96) / price);
        } else {
            accumFeeInHotKey = IHotCurve(hotcurve).accumHotKeyFee() + (IHotCurve(hotcurve).accumTokenFee() * price / (2**96));
        }

        // Get current Price(hotkey/TAO)
        PoolKey memory key = PoolKey({
            currency0: Currency.wrap(address(0)),
            currency1: Currency.wrap(hotKey),                                                                                                                                                                                                                                         
            fee: 10000,
            tickSpacing: 200,
            hooks: IHooks(address(0))
        });

        (uint160 sqrtPriceX96_1, , , ) = IStateView(stateview).getSlot0(key.toId());
        uint256 price_1 = (uint256(sqrtPriceX96_1) * uint256(sqrtPriceX96_1)) / (2**96);

        accumFee = accumFeeInHotKey * (2**96) / price_1;
    }
}
