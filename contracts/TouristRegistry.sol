// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;


import "./AccessControl.sol";

/**
 * @title TouristRegistry
 * @dev The central database for storing tourist data hashes and statuses.
 * @notice Inherits AccessControl to secure its functions.
 */
contract TouristRegistry is AccessControl {

   

    uint256 private _touristIdCounter;
    uint256 public totalActiveTourists;
    uint256 public totalRegisteredTourists;
    
    
    uint256 public constant MAX_SAFETY_SCORE = 100;
    uint256 public constant DEFAULT_SAFETY_SCORE = 80;
    
    
    
    enum TouristStatus { REGISTERED, ACTIVE, CHECK_IN_DUE, MISSING, SAFE, DEPARTED }
    
    
    struct Tourist {
        uint256 id;
        bytes32 identityHash;       // Hash of all off-chain PII
        bytes32 qrCodeHash;         // QR code verification hash
        address issuerAddress;      // Who registered this tourist
        uint256 registrationTime;
        uint256 lastCheckIn;
        TouristStatus status;
        uint8 safetyScore;          // 0-100
        bool isActive;
    }
    
    
    
    mapping(uint256 => Tourist) public tourists;
    mapping(bytes32 => uint256) public qrCodeToTouristId;
    
    
    
    event TouristRegistered(
        uint256 indexed touristId,
        bytes32 indexed identityHash,
        bytes32  qrCodeHash,
        address indexed issuer
    );
    
    event TouristStatusUpdated(
        uint256 indexed touristId,
        TouristStatus newStatus
    );
    
    event SafetyScoreUpdated(
        uint256 indexed touristId,
        uint8 newScore
    );
    
   

    modifier touristMustExist(uint256 _touristId) {
        require(tourists[_touristId].id != 0, "Tourist does not exist");
        _;
    }

    
    constructor() {
        _touristIdCounter = 0;
    }
    
    
    
    /**
     * @dev Registers a new tourist. Now simplified to only store hashes.
     * @notice This function can only be called by an address with the 'Issuer' role.
     */
    function registerTourist(
        bytes32 _identityHash,
        bytes32 _qrCodeHash
    ) external onlyIssuer returns (uint256) {
        require(_identityHash != bytes32(0), "Invalid identity hash");
        require(_qrCodeHash != bytes32(0), "Invalid QR code hash");
        require(qrCodeToTouristId[_qrCodeHash] == 0, "QR code already exists");
        
        _touristIdCounter++;
        uint256 newTouristId = _touristIdCounter;
        
        tourists[newTouristId] = Tourist({
            id: newTouristId,
            identityHash: _identityHash,
            qrCodeHash: _qrCodeHash,
            issuerAddress: msg.sender,
            registrationTime: block.timestamp,
            lastCheckIn: block.timestamp,
            status: TouristStatus.ACTIVE,
            safetyScore: uint8(DEFAULT_SAFETY_SCORE),
            isActive: true
        });
        
        qrCodeToTouristId[_qrCodeHash] = newTouristId;
        
        totalRegisteredTourists++;
        totalActiveTourists++;
        
        emit TouristRegistered(newTouristId, _identityHash, _qrCodeHash, msg.sender);
        
        return newTouristId;
    }
    
   
    
    function updateTouristStatus(
        uint256 _touristId,
        TouristStatus _newStatus
    ) external onlyIssuer touristMustExist(_touristId) {
        Tourist storage tourist = tourists[_touristId];
        
        if (tourist.isActive && _newStatus == TouristStatus.DEPARTED) {
            tourist.isActive = false;
            totalActiveTourists--;
        }

        tourist.status = _newStatus;
        emit TouristStatusUpdated(_touristId, _newStatus);
    }
    
    function updateSafetyScore(
        uint256 _touristId,
        uint8 _newScore
    ) external onlyIssuer touristMustExist(_touristId) {
        require(_newScore <= MAX_SAFETY_SCORE, "Invalid safety score");
        tourists[_touristId].safetyScore = _newScore;
        emit SafetyScoreUpdated(_touristId, _newScore);
    }

    
    
    function getTouristDetails(uint256 _touristId) 
        external view touristMustExist(_touristId) returns (Tourist memory) {
        return tourists[_touristId];
    }

    function getTouristIdByQR(bytes32 _qrCodeHash) 
        external view returns (uint256) {
        return qrCodeToTouristId[_qrCodeHash];
    }
}