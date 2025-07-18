// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import { Hooks } from "v4-core/src/libraries/Hooks.sol";
import { InitializeHook } from "../src/InitializeHook.sol";
import { IPoolManager } from "v4-core/src/interfaces/IPoolManager.sol";
import { HookMiner } from "v4-periphery/src/utils/HookMiner.sol";

/// @notice Mines the address and deploys the Counter.sol Hook contract
contract DeployTest is Script {
    address constant CREATE2_DEPLOYER = address(0x4e59b44847b379578588920cA78FbF26c0B4956C);
    address poolManager = 0x498581fF718922c3f8e6A244956aF099B2652b2b;
    address hotcurve = 0x13687E7D8029aFfF816b0Dbb9668935246F1116e;

    function setUp() public {}

    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        // hook contracts must have specific flags encoded in the address
        uint160 flags = uint160(
            Hooks.BEFORE_INITIALIZE_FLAG
        );

        // Mine a salt that will produce a hook address with the correct flags
        bytes memory constructorArgs = abi.encode(IPoolManager(poolManager), hotcurve);
        (address hookAddress, bytes32 salt) =
            HookMiner.find(CREATE2_DEPLOYER, flags, type(InitializeHook).creationCode, constructorArgs);
        console.log("-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=");
        console.log("hookAddress: ", hookAddress);
        console.log("-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=");
        
        address hook = address(new InitializeHook{salt: salt}(IPoolManager(poolManager), hotcurve));
        require(hook == hookAddress, "DeployTest: hook address mismatch");
        
        vm.stopBroadcast();
    }
}