// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../src/mocks/MockToken.sol";
import "../src/mocks/EulerDonationInsolvencyProtocolMock.sol";
import "../src/mocks/EulerDonationInsolvencyAttacker.sol";
import "../src/EulerDonationInsolvencyResponse.sol";
import "../src/EulerDonationInsolvencyEnvironmentRegistry.sol";

interface VmScript {
    function startBroadcast() external;
    function stopBroadcast() external;
    function addr(uint256 privateKey) external returns (address);
    function envUint(string calldata key) external returns (uint256);
}

contract DeployHoodiSimulation {
    VmScript internal constant vm = VmScript(address(uint160(uint256(keccak256("hevm cheat code")))));

    struct Deployment {
        address token;
        address protocol;
        address attacker;
        address response;
        address registry;
    }

    function run() external returns (Deployment memory out) {
        uint256 deployerKey = vm.envUint("HOODI_PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);
        vm.startBroadcast();
        MockToken token = new MockToken();
        EulerDonationInsolvencyProtocolMock protocol = new EulerDonationInsolvencyProtocolMock(address(token));
        EulerDonationInsolvencyAttacker attacker = new EulerDonationInsolvencyAttacker(address(protocol));
        EulerDonationInsolvencyEnvironmentRegistry registry = new EulerDonationInsolvencyEnvironmentRegistry(keccak256("euler-donation-insolvency-trap-hoodi"), address(protocol), deployer, deployer, true);
        EulerDonationInsolvencyResponse response = new EulerDonationInsolvencyResponse(address(registry));
        protocol.setEmergencyModule(address(response));
        protocol.seedHealthy(address(attacker));
        registry.setConfig(keccak256("euler-donation-insolvency-trap-hoodi"), address(protocol), address(response), address(response), true);
        out = Deployment(address(token), address(protocol), address(attacker), address(response), address(registry));
        vm.stopBroadcast();
    }
}
