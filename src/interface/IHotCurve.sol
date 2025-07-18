// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

struct TokenPriceData {
    uint256 time;
    uint256 open;
    uint256 close;
    uint256 amount;
}
interface IHotCurve {

    function token() external view returns(address);
    function creator() external view returns(address);
    function tokenStartPrice() external view returns(uint256);
    function virtualTokenLp() external view returns(uint256);
    function virtualEthLp() external view returns(uint256);
    function realTokenLp() external view returns(uint256);
    function realEthLp() external view returns(uint256);
    function total() external view returns(uint256);
    function featuredTime() external view returns(uint256);
    function lockTime() external view returns(uint256);
    function lpCreated() external view returns(bool);
    function hook() external view returns(address);
    function startTimestamp() external view returns(uint256);
    function accumHotKeyFee() external view returns(uint256);
    function accumTokenFee() external view returns(uint256);
    function maxBuy() external view returns(uint8);
    function tokenId() external view returns(uint256);
    function refCount() external view returns(uint16);
    function totalRefAmounts() external view returns(uint256);
    function volume() external view returns(uint256);
    function factoryContract() external view returns(address);
    function manager() external view returns(address);
    function getAllPrices() external view returns(TokenPriceData [] memory);
    function name() external view returns(string memory);
    function info() external view returns(string memory);
    function symbol() external view returns(string memory);
    function website() external view returns(string memory);
    function twitter() external view returns(string memory);
    function telegram() external view returns(string memory);
    function discord() external view returns(string memory); 
    function setHook(address _hook) external;
}