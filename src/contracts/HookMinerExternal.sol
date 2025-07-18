// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

import { Hooks } from "v4-core/src/libraries/Hooks.sol";
import { HookMiner } from "v4-periphery/src/utils/HookMiner.sol";
import { IPoolManager } from "v4-core/src/interfaces/IPoolManager.sol";
import { InitializeHook } from "../InitializeHook.sol";

contract HookMinerExternal {
    function getHookAddress(
        address create2Deployer,
        address poolManager,
        address hotLaunchAddr
    ) external view returns (address hookAddress, bytes32 salt) {
        uint160 flags = uint160(Hooks.BEFORE_INITIALIZE_FLAG);
        bytes memory constructorArgs = abi.encode(IPoolManager(poolManager), hotLaunchAddr);
        (hookAddress, salt) =
            HookMiner.find(create2Deployer, flags, type(InitializeHook).creationCode, constructorArgs);
    }
}