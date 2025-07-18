// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

import "../interface/IERC20.sol";
import "../abstract/ReentrancyGuard.sol";
import "../lib/SafeERC20.sol";
import "../interface/IFactoryContract.sol";
import "../interface/IUniswapV3Pool.sol";
import "../interface/ISwapRouterV3.sol";
import "../interface/IUniswapV3Factory.sol";
import "../contracts/Ownable.sol";
import { Currency } from "v4-core/src/types/Currency.sol";
import { PoolKey } from "v4-core/src/types/PoolKey.sol";
import { IHooks } from "v4-core/src/interfaces/IHooks.sol";
import { TickMath } from "v4-core/src/libraries/TickMath.sol";
import { LiquidityAmounts } from "v4-core/test/utils/LiquidityAmounts.sol";
import { Actions } from "v4-periphery/src/libraries/Actions.sol";
import { IPositionManager } from "v4-periphery/src/interfaces/IPositionManager.sol";
import { IAllowanceTransfer } from "permit2/src/interfaces/IAllowanceTransfer.sol";
import { IV4Router } from "v4-periphery/src/interfaces/IV4Router.sol";
import { IUniversalRouter } from "../interface/IUniversalRouter.sol";
import { IV4Quoter } from "v4-periphery/src/interfaces/IV4Quoter.sol";
import { SwapHelper } from "../lib/SwapHelper.sol";


struct PumpData {
    uint256 tokenAmount;
    uint256 ethAmount;
    uint256 virtualEthLp;
    uint256 virtualTokenLp;
    uint256 k;
    uint256 featuredTime;
}

struct AddressData {
    address coinAddr;
    address factoryAddr;
}

contract HotCurves is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;
    address public token;
    address private hotKey = 0x374Ad0440Cd5c8E1A8412C156BeeEcE108EF4bB6;
    address private weth = 0xbb4CdB9CBd36B01bD1cBaEBF2De08d9173bc095c;
    IPositionManager constant posm = IPositionManager(payable(address(0x7A4a5c919aE2541AeD11041A1AEeE68f1287f95b)));
    IAllowanceTransfer constant PERMIT2 = IAllowanceTransfer(address(0x000000000022D473030F116dDEE9F6B43aC78BA3));
    address router = 0xB971eF87ede563556b2ED4b1C0b0019111Dd85d2;
    address factoryV3 = 0xdB1d10011AD0Ff90774D0C6Bb92e5C5c8b4461F7;
    address quoter = 0x9F75dD27D6664c475B90e105573E550ff69437B0;
    address public hook;
    address public creator;
    uint256 public tokenStartPrice;
    uint256 public virtualTokenLp;  // 1073 * (10 ** 6) amounts
    uint256 public virtualEthLp;
    uint256 public constant realTokenLp = 2 * (10 ** 26);
    uint256 public realEthLp;
    uint256 public constant total = 10 ** 27; // 10 ** 9
    uint256 private k;
    uint256 public featuredTime;
    bool public lpCreated;
    uint256 public startTimestamp;
    uint8 public maxBuy;
    uint256 public tokenId;
    uint256 public accumHotKeyFee;
    uint256 public accumTokenFee;
    uint24 public fee = 10000; // 1%
    uint24 public slippage = 2000; // 20%

    // Fun Information
    string public name;
    string public info;
    string public symbol;
    string public website;
    string public twitter;
    string public telegram;
    string public discord;
    mapping(address => mapping(address =>bool)) private contributorSet;

    struct TokenPriceData {
        uint256 time;
        uint256 open;
        uint256 close;
        uint256 amount;
    }
    TokenPriceData[] internal tokenPriceDatas;
    

    mapping(address => uint256) public refAmounts;
    uint16 public refCount;
    uint256 public totalRefAmounts;

    uint256 public volume;

    address public factoryContract;

    receive() external payable {
    }

    constructor(
        address wallet,
        string [] memory tokenDatas,
        uint8 maxBuyAmount,
        AddressData memory _addresses,
        PumpData memory _otherDatas
    ){
        realEthLp = _otherDatas.ethAmount;
        virtualEthLp = _otherDatas.virtualEthLp + _otherDatas.ethAmount;
        virtualTokenLp = _otherDatas.virtualTokenLp - _otherDatas.tokenAmount;
        k = _otherDatas.k;
        featuredTime = _otherDatas.featuredTime;
        tokenStartPrice = _otherDatas.virtualEthLp * 10 ** 12 / _otherDatas.virtualTokenLp;
        token = _addresses.coinAddr;
        maxBuy = maxBuyAmount;
        name = tokenDatas[0];
        symbol = tokenDatas[1];
        info = tokenDatas[2];
        website = tokenDatas[3];
        twitter = tokenDatas[4];
        telegram = tokenDatas[5];
        discord = tokenDatas[6];
        factoryContract = _addresses.factoryAddr;
        startTimestamp = block.timestamp;
        tokenPriceDatas.push(TokenPriceData(startTimestamp, tokenStartPrice, currentTokenPrice(), _otherDatas.ethAmount));
        volume = _otherDatas.ethAmount;
        creator = wallet;
    }

    modifier onlyLive {
        require(lpCreated == false);
        _;
    }

    function buyToken(address _ref, uint256 _minAmountOut) external payable onlyLive nonReentrant {
        uint256 openPrice = currentTokenPrice();
        uint8 mainFee = FactoryContract(factoryContract).mainFee();
        address feeAddress = FactoryContract(factoryContract).devWallet();
        uint256 feeAmount = msg.value * mainFee / 100;

        if (_ref != address(0) && _ref != msg.sender)
        {
            uint256 referFee = feeAmount / 2;
            feeAmount -= referFee;
            if(refAmounts[_ref] == 0){
                refCount ++;
            }
            refAmounts[_ref] += referFee;
            totalRefAmounts += referFee;
            payable(_ref).transfer(referFee);
        }

        uint256 sendingAmount = msg.value * (100 - mainFee) / 100;
        uint256 amounts = tokenAmount(sendingAmount);
        require(amounts >= _minAmountOut, "Slippage");
        uint256 tokenBalance = IERC20(token).balanceOf(msg.sender);
        require(amounts + tokenBalance < total * maxBuy / 100, "Exceed max wallet amount");
        virtualTokenLp -= amounts;
        virtualEthLp += sendingAmount;
        realEthLp += sendingAmount;
        volume += sendingAmount;
        payable(feeAddress).transfer(feeAmount);
        IERC20(token).transfer(msg.sender, amounts);

        tokenPriceDatas.push(TokenPriceData(block.timestamp, openPrice, currentTokenPrice(), sendingAmount));
        uint256 currentMarketCap = tokenPrice() * total / (10 ** 12);
        uint256 finalMarketCap = FactoryContract(factoryContract).marketCap();
        if(finalMarketCap <= currentMarketCap){
            finalize();
        }
        if(contributorSet[msg.sender][address(this)] == false)
        {
            FactoryContract(factoryContract).updateContributors(msg.sender, address(this));
            contributorSet[msg.sender][address(this)] = true;
        }
        
    }

    function sellToken(uint256 _amount, address _ref, uint256 _minAmountOut) external onlyLive nonReentrant {
        uint256 openPrice = currentTokenPrice();
        require(_amount < total * maxBuy / 100, "Exceed max wallet amount");
        uint8 mainFee = FactoryContract(factoryContract).mainFee();
        address feeAddress = FactoryContract(factoryContract).devWallet();
        uint256 ethOutAmount = ethAmount(_amount);
        uint256 feeAmount = ethOutAmount * mainFee / 100;
        uint256 amountAfterFee = ethOutAmount - feeAmount;
        require(amountAfterFee >= _minAmountOut, "Slippage");
        uint256 referFee;

        if(_ref != address(0) && _ref != msg.sender)
        {
            referFee = feeAmount / 2;
            if(refAmounts[_ref] == 0){
                refCount ++;
            }
            refAmounts[_ref] += referFee;
            totalRefAmounts += referFee;
            payable(_ref).transfer(referFee);
        }
        virtualTokenLp += _amount;
        virtualEthLp -= ethOutAmount;
        realEthLp -= ethOutAmount;
        volume += amountAfterFee;
        payable(feeAddress).transfer(feeAmount - referFee);
        payable(msg.sender).transfer(amountAfterFee);
        IERC20(token).transferFrom(msg.sender, address(this), _amount);
        tokenPriceDatas.push(TokenPriceData(block.timestamp, openPrice, currentTokenPrice(), amountAfterFee));
    }

    function tokenAmount(uint256 _ethAmount) internal view returns(uint256) {
        uint256 newEthAmount = virtualEthLp + _ethAmount;
        uint256 newTokenAmount = k / newEthAmount;
        uint256 tokenAmounts = virtualTokenLp - newTokenAmount;
        return tokenAmounts;
    }

    function ethAmount(uint256 _tokenAmount) internal view returns(uint256) {
        uint256 newTokenAmount = virtualTokenLp + _tokenAmount;
        uint256 newEthAmount = k / newTokenAmount;
        uint256 ethAmounts = virtualEthLp - newEthAmount;
        return ethAmounts;
    }
    
    function tokenPrice() public view returns(uint256) {
        return realEthLp * (10 ** 12) / realTokenLp;
    }

    function currentTokenPrice() public view returns(uint256) {
        return (virtualEthLp) * (10 ** 12) / virtualTokenLp;
    }

    function ethOrTokenAmount(uint256 _amount, uint8 _id) external view returns(uint256) {
        uint256 mainFee = FactoryContract(factoryContract).mainFee();
        _amount = (_amount * (100 - mainFee)) / 100;
        if (_id == 0){
            return ethAmount(_amount);
        } else {
            return tokenAmount(_amount);
        }
    }

    function getSqrtPriceX96(uint256 price) internal pure returns (uint160) {
        // sqrtPriceX96 = sqrt(price) * 2^96
        return uint160(sqrt(price) * (2 ** 96) / 10 ** 6);
    }

    function sqrt(uint256 x) internal pure returns (uint256) {
        // Babylonian method for square root calculation
        uint256 z = (x + 1) / 2;
        uint256 y = x;
        while (z < y) {
            y = z;
            z = (x / z + z) / 2;
        }
        return y;
    }

    function finalize() internal {
        lpCreated = true;
        Ownable(token).renounceOwnership();

        (address token0, address token1) = token < hotKey ? (token, hotKey) : (hotKey, token);

        (bool success, ) = FactoryContract(factoryContract).swapHelper().delegatecall(
            abi.encodeWithSignature(
                "swapEthToHotkey(address,address,address,address,uint24,uint24)", 
                factoryV3, router, weth, hotKey, fee, slippage
            )
        );
        require(success, "Delegatecall failed");

        uint256 token0Balance = IERC20(token0).balanceOf(address(this));
        uint256 token1Balance = IERC20(token1).balanceOf(address(this));
        uint160 startingPrice = getSqrtPriceX96(token1Balance * 10 ** 12 / token0Balance);
        // Converts token amounts to liquidity units
        uint128 liquidity = LiquidityAmounts.getLiquidityForAmounts(
            startingPrice,
            TickMath.getSqrtPriceAtTick(-887200),
            TickMath.getSqrtPriceAtTick(887200),
            token0Balance,
            token1Balance
        );
        uint256 amount0Max = token0Balance + 1 wei;
        uint256 amount1Max = token1Balance + 1 wei;
        bytes memory hookData = new bytes(0);
        
        bytes[] memory params = new bytes[](2);
        PoolKey memory pool = PoolKey({
            currency0: Currency.wrap(token0),
            currency1: Currency.wrap(token1),
            fee: 10000,
            tickSpacing: 200,
            hooks: IHooks(hook)
        });
        params[0] = abi.encodeWithSelector(
            posm.initializePool.selector,
            pool,
            startingPrice,
            hookData
        );
        (bytes memory actions, bytes[] memory mintParams) = _mintLiquidityParams(pool, -887200, 887200, liquidity, amount0Max, amount1Max, address(this), hookData);

        params[1] = abi.encodeWithSelector(
            posm.modifyLiquidities.selector, abi.encode(actions, mintParams), block.timestamp + 60
        );

        tokenApprovals(token0, token1);
        tokenId = posm.nextTokenId();
        posm.multicall(params);
    }

    function tokenApprovals(address token0, address token1) internal {        
        IERC20(token0).approve(address(PERMIT2), type(uint256).max);
        PERMIT2.approve(token0, address(posm), type(uint160).max, type(uint48).max);

        IERC20(token1).approve(address(PERMIT2), type(uint256).max);
        PERMIT2.approve(token1, address(posm), type(uint160).max, type(uint48).max);
    }

    function _mintLiquidityParams(
        PoolKey memory poolKey,
        int24 _tickLower,
        int24 _tickUpper,
        uint256 liquidity,
        uint256 amount0Max,
        uint256 amount1Max,
        address recipient,
        bytes memory hookData
    ) internal pure returns (bytes memory, bytes[] memory) {
        bytes memory actions = abi.encodePacked(uint8(Actions.MINT_POSITION), uint8(Actions.SETTLE_PAIR));

        bytes[] memory params = new bytes[](2);
        params[0] = abi.encode(poolKey, _tickLower, _tickUpper, liquidity, amount0Max, amount1Max, recipient, hookData);
        params[1] = abi.encode(poolKey.currency0, poolKey.currency1);
        return (actions, params);
    }

    function collectFee() external returns(uint256 hotKeyFee, uint256 tokenFee) {
        require(lpCreated, "Lp is not created");
        address feeAddress = FactoryContract(factoryContract).devWallet();

        bytes memory actions = abi.encodePacked(uint8(Actions.DECREASE_LIQUIDITY), uint8(Actions.TAKE_PAIR));
        bytes[] memory params = new bytes[](2);
        /// @dev collecting fees is achieved with liquidity=0, the second parameter
        params[0] = abi.encode(tokenId, 0, 0, 0, new bytes(0));
        (address token0, address token1) = token < hotKey ? (token, hotKey) : (hotKey, token);
        Currency currency0 = Currency.wrap(token0);
        Currency currency1 = Currency.wrap(token1);
        params[1] = abi.encode(currency0, currency1, address(this));
        uint256 deadline = block.timestamp + 60;

        posm.modifyLiquidities{value: 0}(
            abi.encode(actions, params),
            deadline
        );

        uint8 share = FactoryContract(factoryContract).sharePercent();
        hotKeyFee = IERC20(hotKey).balanceOf(address(this));
        IERC20(hotKey).transfer(feeAddress, hotKeyFee * share / 100);
        IERC20(hotKey).transfer(creator, hotKeyFee * (100 - share) / 100);
        
        tokenFee = IERC20(token).balanceOf(address(this));
        IERC20(token).transfer(feeAddress, tokenFee * share / 100);
        IERC20(token).transfer(creator, tokenFee * (100 - share) / 100);

        accumHotKeyFee += hotKeyFee;
        accumTokenFee += tokenFee;
    }

    function getAllPrices() external view returns(TokenPriceData [] memory){
        return((tokenPriceDatas));
    }

    function getAllPrices(uint256 startIndex, uint256 count) external view returns (TokenPriceData [] memory){
        require(startIndex < tokenPriceDatas.length, "Invalid start index");
        uint256 length = tokenPriceDatas.length - startIndex;
        if (length > count){
            length = count;
        }
        TokenPriceData[] memory result = new TokenPriceData[](length);
        for (uint256 i = 0; i < length; i++){
            result[i] = tokenPriceDatas[startIndex + i];
        }
        return result;
    }

    function setHook(address _hook) external {
        require(hook == address(0), "Hook already set");
        hook = _hook;
    }

    function setFee(uint24 _fee) external onlyOwner {
        require(_fee <= 10000, "Invalid fee");
        fee = _fee;
    }

    function setSlippage(uint24 _slippage) external onlyOwner {
        require(_slippage <= 10000, "Invalid slippage");
        slippage = _slippage;
    }
}
