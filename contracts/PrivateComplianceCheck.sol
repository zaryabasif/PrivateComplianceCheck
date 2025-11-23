// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {FHE, euint32, ebool, externalEuint32} from "@fhevm/solidity/lib/FHE.sol";
import {SepoliaConfig} from "@fhevm/solidity/config/ZamaConfig.sol";

/// @title Private Compliance Check
/// @author Zama Protocol
contract PrivateComplianceCheck is ZamaEthereumConfig {
    euint32 private _threshold;
    mapping(address => ebool) private _complianceResults;

    address public owner;
    bool private thresholdSet;

    event ThresholdSet(address indexed by);
    event ComplianceChecked(address indexed factory);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
        thresholdSet = false;

        // Initialize threshold to zero (as in AnonymousDepositVerifier)
        _threshold = FHE.asEuint32(0);
        FHE.allowThis(_threshold);
        FHE.allow(_threshold, owner);
    }

    /// @notice Set encrypted threshold (owner only)
    function setEncryptedThreshold(externalEuint32 inputEncryptedThreshold, bytes calldata proof) external onlyOwner {
        require(!thresholdSet, "Threshold already set");

        // Convert external encrypted input
        euint32 encryptedThreshold = FHE.fromExternal(inputEncryptedThreshold, proof);
        _threshold = encryptedThreshold;
        thresholdSet = true;

        // Allow contract and owner to use threshold
        FHE.allowThis(_threshold);
        FHE.allow(_threshold, owner);

        emit ThresholdSet(msg.sender);
    }

    /// @notice Verify compliance: measurement >= threshold
    function verifyCompliance(externalEuint32 encryptedMeasurement, bytes calldata proof) external {
        require(thresholdSet, "Threshold not set");

        // Convert encrypted measurement
        euint32 measurement = FHE.fromExternal(encryptedMeasurement, proof);

        // Check: measurement >= threshold
        ebool isGreater = FHE.gt(measurement, _threshold);
        ebool isEqual = FHE.eq(measurement, _threshold);
        ebool result = FHE.or(isGreater, isEqual);

        // Save result
        _complianceResults[msg.sender] = result;

        // Allow access to result
        FHE.allow(result, owner);
        FHE.allow(result, msg.sender);
        FHE.allowThis(result);

        emit ComplianceChecked(msg.sender);
    }

    /// @notice Get encrypted compliance result handle for caller
    function getComplianceResult() external view returns (bytes32) {
        return FHE.toBytes32(_complianceResults[msg.sender]);
    }

    /// @notice Make result publicly decryptable (owner only)
    function publishResult(address factory) external onlyOwner {
        ebool result = _complianceResults[factory];
        FHE.makePubliclyDecryptable(result);
    }

    /// @notice Check if threshold is set
    function isThresholdSet() external view returns (bool) {
        return thresholdSet;
    }

    /// @notice Grant access to compliance result for specific address
    function grantResultAccess(address factory, address to) external onlyOwner {
        require(to != address(0), "invalid address");
        FHE.allow(_complianceResults[factory], to);
    }

    /// @notice Get threshold handle (owner only, for debugging)
    function getThresholdHandle() external view onlyOwner returns (bytes32) {
        return FHE.toBytes32(_threshold);
    }

    /// @notice TESTING ONLY: Set threshold as plaintext (remove in production)
    function setThresholdPlain(uint32 value) external onlyOwner {
        _threshold = FHE.asEuint32(value);
        thresholdSet = true;
        FHE.allowThis(_threshold);
        FHE.allow(_threshold, owner);
        emit ThresholdSet(msg.sender);
    }
}
