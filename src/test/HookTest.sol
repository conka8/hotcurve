// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

import "forge-std/Test.sol";
import { Hooks } from "v4-core/src/libraries/Hooks.sol";
import { InitializeHook } from "../InitializeHook.sol";
import { IPoolManager } from "v4-core/src/interfaces/IPoolManager.sol";
import { HookMiner } from "v4-periphery/src/utils/HookMiner.sol";

contract HookTest is Test {
    address constant CREATE2_DEPLOYER = address(0x4e59b44847b379578588920cA78FbF26c0B4956C);
    address poolManager = 0x498581fF718922c3f8e6A244956aF099B2652b2b;
    address hotLaunchAddr = 0x2A0C57D9CACaa6E0D9BC2E780E24c41F44D28Be3;

    function setUp() public {
    }

    function test() public {
        uint160 flags = uint160(
            Hooks.BEFORE_INITIALIZE_FLAG
        );

        // Mine a salt that will produce a hook address with the correct flags
        bytes memory constructorArgs = abi.encode(IPoolManager(poolManager), hotLaunchAddr);
        (address hookAddress, bytes32 salt) =
            HookMiner.find(address(this), flags, type(InitializeHook).creationCode, constructorArgs);
        emit log_string("-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=");
        emit log_bytes32(salt);        
        console.log("hookAddress: ", hookAddress);
        emit log_string("-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=");
        
        address hook = address(new InitializeHook{salt: salt}(IPoolManager(poolManager), hotLaunchAddr));
        assertEq(hook, hookAddress);
    }
}
