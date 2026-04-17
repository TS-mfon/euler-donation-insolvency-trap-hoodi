// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../src/mocks/MockToken.sol";
import "../src/mocks/EulerDonationInsolvencyProtocolMock.sol";
import "../src/mocks/EulerDonationInsolvencyAttacker.sol";
import "../src/EulerDonationInsolvencyResponse.sol";

interface VmScript {
    function startBroadcast() external;
    function stopBroadcast() external;
}

contract DeployHoodiSimulation {
    VmScript internal constant vm = VmScript(address(uint160(uint256(keccak256("hevm cheat code")))));

    struct Deployment {
        address token;
        address protocol;
        address attacker;
        address response;
    }

    Deployment public deployment;

    function run() external returns (Deployment memory out) {
        vm.startBroadcast();
        MockToken token = new MockToken();
        EulerDonationInsolvencyProtocolMock protocol = new EulerDonationInsolvencyProtocolMock();
        EulerDonationInsolvencyAttacker attacker = new EulerDonationInsolvencyAttacker(address(protocol));
        EulerDonationInsolvencyResponse response = new EulerDonationInsolvencyResponse();
        protocol.setToken(address(token));
        protocol.seedHealthy(address(attacker));
        out = Deployment(address(token), address(protocol), address(attacker), address(response));
        deployment = out;
        vm.stopBroadcast();
    }
}
