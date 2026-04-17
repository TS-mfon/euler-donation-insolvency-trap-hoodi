// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IMockToken {
    function mint(address to, uint256 amount) external;
    function balanceOf(address owner) external view returns (uint256);
}

contract EulerDonationInsolvencyProtocolMock {
    address public owner;
    address public emergencyModule;
    address public token;
    address public attacker;
    bool public paused;
    bool public staged;
    uint256 public totalCollateralValue;
    uint256 public totalDebtValue;
    uint256 public reserveBalance;
    uint256 public totalBorrows;
    uint256 public accountHealth;

    error NotOwner();
    error NotEmergencyModule();
    error ProtocolPaused();

    constructor(address token_) {
        owner = msg.sender;
        token = token_;
    }

    function setEmergencyModule(address emergencyModule_) external {
        _claimOwnerIfNeeded();
        if (msg.sender != owner) revert NotOwner();
        emergencyModule = emergencyModule_;
    }

    function setToken(address token_) external {
        _claimOwnerIfNeeded();
        if (msg.sender != owner) revert NotOwner();
        token = token_;
    }

    function seedHealthy(address attacker_) external {
        _claimOwnerIfNeeded();
        if (msg.sender != owner) revert NotOwner();
        attacker = attacker_;
        paused = false;
        staged = false;
        totalCollateralValue = 1_000_000e18;
        totalDebtValue = 300_000e18;
        reserveBalance = 10_000e18;
        totalBorrows = 300_000e18;
        accountHealth = 2e18;
    }

    function stageDonationInsolvency() external {
        if (paused) revert ProtocolPaused();
        totalCollateralValue = 500_000e18;
        totalDebtValue = 700_000e18;
        reserveBalance = 350_000e18;
        totalBorrows = 700_000e18;
        accountHealth = 7e17;
        staged = true;
    }

    function withdrawBrokenCollateral() external {
        if (paused) revert ProtocolPaused();
        require(staged, "EXPLOIT_NOT_STAGED");
        IMockToken(token).mint(attacker, 100e18);
    }

    function emergencyPause() external {
        if (msg.sender != emergencyModule) revert NotEmergencyModule();
        paused = true;
    }

    function attackerBalance() external view returns (uint256) {
        return IMockToken(token).balanceOf(attacker);
    }

    function getMetrics() external view returns (uint256, uint256, uint256, uint256, uint256, uint256, bool) {
        return (totalCollateralValue, totalDebtValue, reserveBalance, totalBorrows, accountHealth, block.number, paused);
    }

    function _claimOwnerIfNeeded() internal {
        if (owner == address(0)) owner = msg.sender;
    }
}
