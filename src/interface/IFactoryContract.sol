// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

interface FactoryContract {
    function devWallet() external view returns(address);
    function swapHelper() external view returns(address);
    function mainFee() external view returns(uint8);
    function sharePercent() external view returns(uint8);
    function marketCap() external view returns(uint256);
    function updateContributors(address _user, address _hotLaunch) external ;
}