// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import { ERC20 } from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import { TestCamelot } from "../src/TestCamelot.sol";

contract Coin is ERC20 {
    constructor(string memory name, string memory symbol) ERC20(name, symbol) {
        _mint(msg.sender, 1000000 * 10 ** decimals());
    }
}

/// @notice Mines the address and deploys the Counter.sol Hook contract
contract DeployCamelotTest is Script {
    address token = 0xCbe55bac039B5B6F8F57b3edF6D89A3605dcE094;
    address hotKey = 0x6d13239F1f30B53BBda3Ce840B40f8Be074382AC;

    function setUp() public {}

    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);
        address test = address(new TestCamelot(token, hotKey));
        console.log("-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=");
        console.log("test deployed at: ", test);
        console.log("-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=");
        
        vm.stopBroadcast();
    }
}
