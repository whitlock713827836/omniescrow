// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// OmniEscrow — Trustless USDC escrow with arbiter
contract OmniEscrow {
    address public owner;
    struct Deal {
        address buyer; address seller; address arbiter;
        uint256 amount; bool released; bool refunded;
    }
    Deal[] public deals;
    event DealCreated(uint256 indexed id, address buyer, address seller, uint256 amount);
    event Released(uint256 indexed id, address seller);
    event Refunded(uint256 indexed id, address buyer);
    constructor() { owner = msg.sender; }
    function createDeal(address seller, address arbiter) external payable returns (uint256) {
        require(msg.value > 0, "Zero USDC");
        deals.push(Deal(msg.sender, seller, arbiter, msg.value, false, false));
        emit DealCreated(deals.length - 1, msg.sender, seller, msg.value);
        return deals.length - 1;
    }
    function release(uint256 id) external {
        Deal storage d = deals[id];
        require(!d.released && !d.refunded, "Already settled");
        require(msg.sender == d.buyer || msg.sender == d.arbiter, "Unauthorized");
        d.released = true;
        payable(d.seller).transfer(d.amount);
        emit Released(id, d.seller);
    }
    function refund(uint256 id) external {
        Deal storage d = deals[id];
        require(!d.released && !d.refunded, "Already settled");
        require(msg.sender == d.arbiter || msg.sender == d.seller, "Unauthorized");
        d.refunded = true;
        payable(d.buyer).transfer(d.amount);
        emit Refunded(id, d.buyer);
    }
    function dealCount() external view returns (uint256) { return deals.length; }
}