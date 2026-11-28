// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title TapeGateAnchor — attestation log for TapeGate on X Layer
/// @notice Deliberately holds NO funds in v1. It anchors:
///         (1) which TapeOut circuit is the canonical release gate, and
///         (2) a hash of each off-chain/on-chain verification run,
///         so any escrow UI or marketplace can check that a release
///         decision matches the taped-out logic. Fund-holding escrow is
///         a post-hackathon step and must be audited before use.
contract TapeGateAnchor {
    address public owner;
    address public tapeoutFactory;   // X Layer TapeOut factory (set at deploy)
    address public processor;        // TapeOut processor contract of the gate circuit
    uint256 public circuitId;        // circuit #ID within the processor (0 = not set yet)
    bool public circuitSet;

    struct Attestation {
        bytes32 dealId;
        bytes32 inputsHash;   // keccak256 of the 4 gate inputs used
        bool release;
        uint64 timestamp;
        address reporter;
    }

    Attestation[] public attestations;
    event CircuitSet(address indexed processor, uint256 indexed circuitId);
    event Attested(uint256 indexed index, bytes32 indexed dealId, bool release);

    modifier onlyOwner() { require(msg.sender == owner, "not owner"); _; }

    constructor(address _tapeoutFactory) {
        owner = msg.sender;
        tapeoutFactory = _tapeoutFactory;
    }

    function setCircuit(address _processor, uint256 _circuitId) external onlyOwner {
        processor = _processor;
        circuitId = _circuitId;
        circuitSet = true;
        emit CircuitSet(_processor, _circuitId);
    }

    /// @notice Record a verification run. The caller is asserting it executed
    ///         the gate circuit (on-chain read is free) with inputs hashing to
    ///         `inputsHash` and obtained `release`. Anyone can re-run and dispute.
    function attest(bytes32 dealId, bytes32 inputsHash, bool release) external returns (uint256 index) {
        attestations.push(Attestation(dealId, inputsHash, release, uint64(block.timestamp), msg.sender));
        index = attestations.length - 1;
        emit Attested(index, dealId, release);
    }

    function attestationCount() external view returns (uint256) { return attestations.length; }
}
