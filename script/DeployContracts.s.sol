// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import { HotCurvesInfo } from "../src/contracts/HotCurvesInfo.sol";
import { Multicall } from "../src/Multicall.sol";
import { HotCurvesFactory } from "../src/HotCurvesFactory.sol";
import { Hooks } from "v4-core/src/libraries/Hooks.sol";
import { InitializeHook } from "../src/InitializeHook.sol";
import { HotCurvesDeployer } from "../src/contracts/HotCurvesDeployer.sol";
import { IPoolManager } from "v4-core/src/interfaces/IPoolManager.sol";
import { HookMiner } from "v4-periphery/src/utils/HookMiner.sol";
import { HookMinerExternal } from "../src/contracts/HookMinerExternal.sol";

/// @notice Mines the address and deploys the Counter.sol Hook contract
contract DeployContracts is Script {
    address feeAddress = 0x85afFFfF30c88846Ea2845b36F65CFC4D17505CD;
    uint256 feeAmount = 0.0012 ether;
    uint256[4] featuredAmounts = [0, 0.12 ether, 0.18 ether, 0.24 ether];
    uint256 virtualEthLp = 0.78 ether;
    uint256 marketCap = 11.5 ether;
    address swapHelper = 0xDB32a04AA9D177D335874A2851b0cEC5631775a5;
    function setUp() public {}

    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);
        address hotCurvesDeployer = address(new HotCurvesDeployer());
        address hookMinerExternal = address(new HookMinerExternal());
        address hotcurvesInfo = address(new HotCurvesInfo());
        address factory = address(new HotCurvesFactory(feeAddress, feeAmount, featuredAmounts, virtualEthLp, marketCap, swapHelper, hotCurvesDeployer, hookMinerExternal));
        address multicall = address(new Multicall(factory, hotcurvesInfo));
        console.log("-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=");
        console.log("info deployed at: ", hotcurvesInfo);
        console.log("factory deployed at: ", factory);
        console.log("multicall deployed at: ", multicall);
        console.log("-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=");
        
        vm.stopBroadcast();
    }
}
