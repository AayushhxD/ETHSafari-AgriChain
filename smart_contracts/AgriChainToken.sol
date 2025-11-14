// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract AgriChainToken is ERC721, Ownable {
    struct Crop {
        string cropType;
        string imageHash;
        uint256 price;
        address owner;
        bool isSold;
    }

    mapping(uint256 => Crop) public crops;
    uint256 public nextTokenId;

    event CropTokenized(address indexed farmer, uint256 tokenId, string cropType, uint256 price);
    event CropSold(address indexed buyer, uint256 tokenId, uint256 price);

    constructor() ERC721("AgriChainToken", "ACT") {}

    function tokenizeCrop(string memory cropType, string memory imageHash, uint256 price) public {
        crops[nextTokenId] = Crop(cropType, imageHash, price, msg.sender, false);
        _mint(msg.sender, nextTokenId);
        emit CropTokenized(msg.sender, nextTokenId, cropType, price);
        nextTokenId++;
    }

    function buyCrop(uint256 tokenId) public payable {
        Crop storage crop = crops[tokenId];
        require(!crop.isSold, "Crop already sold");
        require(msg.value >= crop.price, "Insufficient payment");
        payable(crop.owner).transfer(crop.price);
        crop.owner = msg.sender;
        crop.isSold = true;
        _transfer(crop.owner, msg.sender, tokenId);
        emit CropSold(msg.sender, tokenId, crop.price);
    }

    function getCrop(uint256 tokenId) public view returns (Crop memory) {
        return crops[tokenId];
    }
}
