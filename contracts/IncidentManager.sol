// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./AccessControl.sol";


interface ITouristRegistry {
    enum TouristStatus { REGISTERED, ACTIVE, CHECK_IN_DUE, MISSING, SAFE, DEPARTED }
    function updateTouristStatus(uint256 touristId, TouristStatus newStatus) external;
}

/**
 * @title IncidentManager
 * @dev Manages the recording of SOS alerts and other critical incidents.
 * @notice Inherits AccessControl for security. Interacts with TouristRegistry.
 */
contract IncidentManager is AccessControl {
    // State variable to hold the address of the main TouristRegistry
    ITouristRegistry public touristRegistry;

    // Data structure for an incident
    struct Incident {
        uint256 id;
        bytes32 touristIdHash; // The hash of the tourist's ID
        bytes32 incidentDataHash; // A hash of detailed off-chain data
        uint256 timestamp;
    }

    // Storage for all incidents
    Incident[] public incidents;
    uint256 private _incidentCounter;

    // Event for logging new incidents
    event IncidentRecorded(
        uint256 indexed incidentId,
        bytes32 indexed touristIdHash,
        address indexed reportedBy,
        uint256 timestamp
    );

    /**
     * @dev Sets the address of the main TouristRegistry contract during deployment.
     * @param _touristRegistryAddress The deployed address of TouristRegistry.
     */
    constructor(address _touristRegistryAddress) {
        require(_touristRegistryAddress != address(0), "IncidentManager: Invalid address");
        touristRegistry = ITouristRegistry(_touristRegistryAddress);
    }

    /**
     * @notice Records an SOS incident for a given tourist.
     * @dev Can only be called by an authorized issuer. Updates status in TouristRegistry.
     * @param _touristId The ID of the tourist reporting the incident.
     * @param _incidentDataHash A hash of off-chain incident data (location, media, etc.).
     * @param _touristIdHash The hash of the tourist's ID documents for logging.
     */
    function recordSOSIncident(
        uint256 _touristId,
        bytes32 _incidentDataHash,
        bytes32 _touristIdHash
    ) external onlyIssuer {
        _incidentCounter++;
        uint256 newIncidentId = _incidentCounter;

        
        incidents.push(
            Incident({
                id: newIncidentId,
                touristIdHash: _touristIdHash,
                incidentDataHash: _incidentDataHash,
                timestamp: block.timestamp
            })
        );
        
       
        emit IncidentRecorded(newIncidentId, _touristIdHash, msg.sender, block.timestamp);

        
        touristRegistry.updateTouristStatus(_touristId, ITouristRegistry.TouristStatus.MISSING);
    }

    
    function getIncidentCount() external view returns (uint256) {
        return incidents.length;
    }
}
