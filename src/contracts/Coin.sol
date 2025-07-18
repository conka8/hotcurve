// SPDX-License-Identifier: MIT
// Launched on hotcurves.fun
pragma solidity ^0.8.9;

import "../contracts/ERC20.sol";
import "../contracts/Ownable.sol";

contract Coin is ERC20, Ownable {
    using SafeMath for uint256;
    // Description 
    string public _description;

    constructor(
        address wallet,
        string [] memory tokenDatas,
        uint256 supply,
        uint8 decimals
                ) ERC20(tokenDatas[0], tokenDatas[1], decimals) {
        // set owner
        transferOwnership(msg.sender);

        // name
        _name = tokenDatas[0];
        _symbol = tokenDatas[1];
        _description = tokenDatas[2];
        // uint256 totalSupply = supply * (10 ** decimals);
        _mint(wallet, supply * (10 ** decimals));
    }

    function _transfer(
        address sender,
        address recipient,
        uint256 amount
        
    ) internal override {
        if (amount == 0) {
            super._transfer(sender, recipient, 0);
            return;
        }
        super._transfer(sender, recipient, amount);
        // if owner is not address 0 means this is not launched
        if (owner() != address(0)) {
            // hotlaunch token - can't send tokens to pair before launch
            require(
                // check if to is a contract
                !_isContract(recipient) || sender == owner() || recipient == owner(),
                "Can't send tokens to contracts before launch"
            );
        }
    }

    function _isContract(address _addr) private view returns (bool) {
        uint32 size;
        assembly {
            size := extcodesize(_addr)
        }
        return (size > 0);
    }
}