// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgriChainNFT {
    event CropTokenized(address indexed farmer, uint256 tokenId, string cropType, uint256 price);
    event CropSold(address indexed buyer, uint256 tokenId, uint256 price);

    struct Crop {
        string cropType;
        string imageHash;
        uint256 price;
        address owner;
    }

    mapping(uint256 => Crop) public crops;
    uint256 public nextTokenId;

    function tokenizeCrop(string memory cropType, string memory imageHash, uint256 price) public {
        crops[nextTokenId] = Crop(cropType, imageHash, price, msg.sender);
        emit CropTokenized(msg.sender, nextTokenId, cropType, price);
        nextTokenId++;
    }

    function buyCrop(uint256 tokenId) public payable {
        Crop storage crop = crops[tokenId];
        require(msg.value >= crop.price, "Insufficient payment");
        payable(crop.owner).transfer(crop.price);
        crop.owner = msg.sender;
        emit CropSold(msg.sender, tokenId, crop.price);
    }
}
