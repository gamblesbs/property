// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ZamaEthereumConfig} from "@fhevm/solidity/config/ZamaConfig.sol";
import {euint32} from "@fhevm/solidity/lib/FHE.sol";

// property registry with encrypted ownership records
contract PropertyRegistry is ZamaEthereumConfig {
    struct PropertyRecord {
        address owner;
        string propertyId;   // unique property identifier
        euint32 value;       // encrypted property value
        uint256 acquiredAt;
    }
    
    struct Transfer {
        address from;
        address to;
        euint32 price;       // encrypted transfer price
        uint256 timestamp;
    }
    
    mapping(string => PropertyRecord) public properties;
    mapping(string => Transfer[]) public transferHistory;
    
    event PropertyRegistered(string indexed propertyId, address owner);
    event PropertyTransferred(string indexed propertyId, address from, address to);
    
    function registerProperty(
        string memory propertyId,
        euint32 encryptedValue
    ) external {
        require(properties[propertyId].owner == address(0), "Already registered");
        
        properties[propertyId] = PropertyRecord({
            owner: msg.sender,
            propertyId: propertyId,
            value: encryptedValue,
            acquiredAt: block.timestamp
        });
        
        emit PropertyRegistered(propertyId, msg.sender);
    }
    
    function transferProperty(
        string memory propertyId,
        address to,
        euint32 encryptedPrice
    ) external {
        PropertyRecord storage property = properties[propertyId];
        require(property.owner == msg.sender, "Not owner");
        require(to != address(0), "Invalid recipient");
        
        transferHistory[propertyId].push(Transfer({
            from: msg.sender,
            to: to,
            price: encryptedPrice,
            timestamp: block.timestamp
        }));
        
        property.owner = to;
        property.acquiredAt = block.timestamp;
        
        emit PropertyTransferred(propertyId, msg.sender, to);
    }
    
    function getTransferCount(string memory propertyId) external view returns (uint256) {
        return transferHistory[propertyId].length;
    }
}

