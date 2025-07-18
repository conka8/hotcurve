// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

import "./HotCurves.sol";

contract HotCurvesDeployer {
    event HotCurvesDeployed(address indexed owner, address indexed hotCurvesAddress);

    function deployHotCurves(
        address owner,
        string[] memory tokenDatas,
        uint8 maxBuyAmount,
        AddressData memory addressData,
        PumpData memory pumpData
    ) external returns (address) {
        HotCurves hotCurves = new HotCurves(owner, tokenDatas, maxBuyAmount, addressData, pumpData);
        emit HotCurvesDeployed(owner, address(hotCurves));
        return address(hotCurves);
    }
}