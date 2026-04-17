// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./EulerDonationInsolvencyProtocolMock.sol";

contract EulerDonationInsolvencyAttacker {
    EulerDonationInsolvencyProtocolMock public immutable protocol;

    constructor(address target) {
        protocol = EulerDonationInsolvencyProtocolMock(target);
    }

    function stageExploit() external {
        protocol.stageDonationInsolvency();
    }

    function completeExploit() external {
        protocol.withdrawBrokenCollateral();
    }
}
