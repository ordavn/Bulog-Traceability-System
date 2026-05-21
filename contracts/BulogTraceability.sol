// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract BulogTraceability {
    
    // Defines the central administrator (e.g., BULOG central authority/System Admin)
    address public admin;

    // Structure to hold the immutable data for each rice batch
    struct Batch {
        string batchID;
        string farmerName;
        string location;
        uint256 harvestTimestamp;
        uint256 processedWeight;
        bool isProcessed;
        bool isRegistered;
    }

    // Maps a unique string (Batch ID) to its corresponding Batch data
    mapping(string => Batch) private batches;
    
    // Maps wallet addresses to a boolean to check if they are an authorized milling facility
    mapping(address => bool) public authorizedMillers;

    // Events to log transactions on the blockchain permanently
    event HarvestRegistered(string batchID, string farmerName, uint256 timestamp);
    event MillingUpdated(string batchID, uint256 processedWeight, uint256 timestamp);

    // Modifier to restrict access to the Admin only
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this action");
        _;
    }

    // Modifier to restrict access to Authorized Millers
    modifier onlyAuthorizedMiller() {
        require(authorizedMillers[msg.sender] || msg.sender == admin, "Only authorized miller can perform this action");
        _;
    }

    // Constructor runs once when the contract is deployed
    constructor() {
        admin = msg.sender; // The wallet that deploys the contract becomes the Admin
    }

    // Function for the Admin to add a new milling facility wallet address
    function addMiller(address _miller) public onlyAdmin {
        authorizedMillers[_miller] = true;
    }

    // Register Harvest
    function registerHarvest(
        string memory _batchID,
        string memory _farmerName,
        string memory _location
    ) public onlyAdmin {
        // Prevents duplicate data entry
        require(!batches[_batchID].isRegistered, "Batch ID already exists");

        // Saves the new batch to the blockchain
        batches[_batchID] = Batch({
            batchID: _batchID,
            farmerName: _farmerName,
            location: _location,
            harvestTimestamp: block.timestamp, // Automatically grabs the current network time
            processedWeight: 0,
            isProcessed: false,
            isRegistered: true
        });

        emit HarvestRegistered(_batchID, _farmerName, block.timestamp);
    }

    //Update Milling Status 
    function updateMillingStatus(
        string memory _batchID,
        uint256 _processedWeight
    ) public onlyAuthorizedMiller {
        require(batches[_batchID].isRegistered, "Batch ID does not exist");
        require(!batches[_batchID].isProcessed, "Batch is already processed");

        // Updates the state of the batch
        batches[_batchID].processedWeight = _processedWeight;
        batches[_batchID].isProcessed = true;

        emit MillingUpdated(_batchID, _processedWeight, block.timestamp);
    }

    // Consumer Verification
    // The 'view' keyword ensures this function costs zero gas to run
    function getBatchDetails(string memory _batchID) public view returns (
        string memory farmerName,
        string memory location,
        uint256 harvestTimestamp,
        uint256 processedWeight,
        bool isProcessed
    ) {
        require(batches[_batchID].isRegistered, "Batch ID does not exist");

        Batch memory b = batches[_batchID];
        
        return (
            b.farmerName,
            b.location,
            b.harvestTimestamp,
            b.processedWeight,
            b.isProcessed
        );
    }
}