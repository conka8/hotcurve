// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

import "./interface/IERC20.sol";
import "./interface/IHotCurve.sol";
import "./contracts/Ownable.sol";
import "./lib/SafeERC20.sol";
import "./contracts/Coin.sol";
import "./contracts/HotCurvesDeployer.sol";
import "./contracts/HookMinerExternal.sol";
import { InitializeHook } from "./InitializeHook.sol";
import { IPoolManager } from "v4-core/src/interfaces/IPoolManager.sol";

contract HotCurvesFactory is Ownable {
    using SafeERC20 for IERC20;
    address[] private allHotLaunchs;
    address payable public devWallet;
    uint256 private feeAmount;
    uint256[4] private featuredAmounts;
    uint256[4] private featuredTimes = [0, 604800, 1209600, 2592000];
    uint8 public mainFee = 1;  // default trade fee is 1%
    uint8 public sharePercent = 50;
    mapping(address => address[]) private hotLaunchLists;
    uint256 private virtualTokenLp = 1073 * (10 ** 24);  // 1073 * (10 ** 6) amounts
    uint256 private virtualEthLp;
    uint256 public marketCap;
    mapping(address => address[]) private userContributors;
    mapping(address => bool) private hotLaunchAddresses;
    address poolManager = 0x28e2Ea090877bF75740558f6BFB36A5ffeE9e9dF;
    address public swapHelper;
    address public hotCurvesDeployer;
    address public hookMinerExternal;

    constructor(
        address _feeAddress,
        uint256 _feeAmount,
        uint256[4] memory _featuredAmounts,
        uint256 _virtualEthLp,
        uint256 _marketCap,
        address _swapHelper,
        address _hotCurvesDeployer,
        address _hookMinerExternal
    ) {
        devWallet = payable(_feeAddress);
        feeAmount = _feeAmount;
        featuredAmounts = _featuredAmounts;
        virtualEthLp = _virtualEthLp;
        marketCap = _marketCap;
        swapHelper = _swapHelper;
        hotCurvesDeployer = _hotCurvesDeployer;
        hookMinerExternal = _hookMinerExternal;
    }
    
    receive() external payable {
    }
    
    function createHotLaunch(
        string [] memory tokenDatas, //name, symbol, description, website, twitter, telegram, discord
        uint8 maxBuyAmount,
        uint8 featureNumber
    ) external payable returns (address) {        
        require(msg.value >= feeAmount + featuredAmounts[featureNumber], "Insufficient Amount");
        devWallet.transfer(feeAmount + featuredAmounts[featureNumber]);

        Coin coin = new Coin(address(this), tokenDatas, 1000000000, 18);

        uint256 tokenBalance = IERC20(coin).balanceOf(address(this));

        uint256 tokenAmount;
        {
            uint256 newEthLp = virtualEthLp + (msg.value - feeAmount - featuredAmounts[featureNumber]);
            uint256 newTokenLp = virtualEthLp * virtualTokenLp / newEthLp;
            tokenAmount = virtualTokenLp - newTokenLp;
        }

        require(maxBuyAmount == 1 || maxBuyAmount == 2 || maxBuyAmount == 100);
        require(tokenAmount <= tokenBalance * maxBuyAmount / 100);
        PumpData memory pumpData = PumpData(
            tokenAmount,
            msg.value - feeAmount - featuredAmounts[featureNumber],
            virtualEthLp,
            virtualTokenLp,
            virtualEthLp * virtualTokenLp,
            block.timestamp + featuredTimes[featureNumber]
        );

        AddressData memory addressData = AddressData(
            address(coin),
            address(this)
        );

        address hotLaunchAddr = HotCurvesDeployer(hotCurvesDeployer).deployHotCurves(msg.sender, tokenDatas, maxBuyAmount, addressData, pumpData);
        payable(hotLaunchAddr).transfer(msg.value - feeAmount - featuredAmounts[featureNumber]);

        (address hookAddress, bytes32 salt) =
            HookMinerExternal(hookMinerExternal).getHookAddress(address(this), poolManager, hotLaunchAddr);
        
        address hookAddr = address(new InitializeHook{salt: salt}(IPoolManager(poolManager), hotLaunchAddr));
        require(hookAddr == hookAddress, "hook address mismatch");
        IHotCurve(hotLaunchAddr).setHook(hookAddr);

        IERC20(coin).transfer(hotLaunchAddr, tokenBalance - tokenAmount);
        IERC20(coin).transfer(msg.sender, tokenAmount);
        Ownable(coin).transferOwnership(hotLaunchAddr);
        allHotLaunchs.push(hotLaunchAddr);
        hotLaunchLists[msg.sender].push(hotLaunchAddr);
        hotLaunchAddresses[hotLaunchAddr] = true;
        return hotLaunchAddr;
    }

    function updateDatas(uint256 _newFee, uint8 _mainFee, uint8 _sharePercent, uint256 _marketCap, address payable _newDev, uint256[4] memory _featuredTimes) external onlyOwner{
        feeAmount = _newFee;
        mainFee = _mainFee;
        sharePercent = _sharePercent;
        marketCap = _marketCap;
        devWallet = _newDev;
        featuredTimes = _featuredTimes;
    }

    function updateContributors(address _user, address _hotLaunch) external {
        require(hotLaunchAddresses[msg.sender] == true);
        userContributors[_user].push(_hotLaunch);
    }

    function getUserContributorAddresses(address _user) external view returns(address [] memory){
        return((userContributors[_user]));
    }

    function getAllAddresses() external view returns(address [] memory){
        return((allHotLaunchs));
    }

    function funUserLists(address _user) external view returns (address [] memory){
        return (hotLaunchLists[_user]);
    }
}