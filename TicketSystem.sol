// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TicketSystem {

    address public admin;
    uint256 public ticketCount = 0;

    constructor() {
        admin = msg.sender;
    }

    struct Ticket {
        uint256 id;
        string eventName;
        address owner;
        string uniqueCode;
        bool isValid;
        uint256 createdAt;
    }

    mapping(uint256 => Ticket) public tickets;
    mapping(string => bool) private usedCodes;

    event TicketCreated(
        uint256 id,
        string eventName,
        address owner,
        string uniqueCode,
        uint256 createdAt
    );

    event TicketTransferred(
        uint256 id,
        address from,
        address to
    );

    event TicketInvalidated(
        uint256 id
    );

    event AdminChanged(
        address oldAdmin,
        address newAdmin
    );

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin allowed");
        _;
    }

    modifier ticketExists(uint256 _id) {
        require(_id > 0 && _id <= ticketCount, "Invalid ticket ID");
        _;
    }

    function createTicket(
        string memory _eventName,
        string memory _uniqueCode
    ) public {

        require(bytes(_eventName).length > 0, "Event name required");
        require(bytes(_uniqueCode).length > 0, "Code required");
        require(!usedCodes[_uniqueCode], "Code already used");

        ticketCount++;

        tickets[ticketCount] = Ticket(
            ticketCount,
            _eventName,
            msg.sender,
            _uniqueCode,
            true,
            block.timestamp
        );

        usedCodes[_uniqueCode] = true;

        emit TicketCreated(
            ticketCount,
            _eventName,
            msg.sender,
            _uniqueCode,
            block.timestamp
        );
    }

    function transferTicket(
        uint256 _id,
        address _to
    )
        public
        ticketExists(_id)
    {
        require(tickets[_id].isValid, "Ticket invalid");
        require(tickets[_id].owner == msg.sender, "Not owner");
        require(_to != address(0), "Invalid address");
        require(_to != msg.sender, "Cannot transfer to yourself");

        address oldOwner = tickets[_id].owner;
        tickets[_id].owner = _to;

        emit TicketTransferred(_id, oldOwner, _to);
    }

    function verifyTicket(
        uint256 _id,
        string memory _code
    )
        public
        view
        ticketExists(_id)
        returns (bool)
    {
        Ticket memory t = tickets[_id];

        if (
            t.isValid &&
            keccak256(bytes(t.uniqueCode)) ==
            keccak256(bytes(_code))
        ) {
            return true;
        }

        return false;
    }

    function getOwner(
        uint256 _id
    )
        public
        view
        ticketExists(_id)
        returns (address)
    {
        return tickets[_id].owner;
    }

    function getTicket(
        uint256 _id
    )
        public
        view
        ticketExists(_id)
        returns (
            uint256 id,
            string memory eventName,
            address owner,
            bool isValid,
            uint256 createdAt
        )
    {
        Ticket memory t = tickets[_id];

        return (
            t.id,
            t.eventName,
            t.owner,
            t.isValid,
            t.createdAt
        );
    }

    function invalidateTicket(
        uint256 _id
    )
        public
        onlyAdmin
        ticketExists(_id)
    {
        tickets[_id].isValid = false;

        emit TicketInvalidated(_id);
    }

    function changeAdmin(
        address newAdmin
    )
        public
        onlyAdmin
    {
        require(newAdmin != address(0), "Invalid address");

        address old = admin;
        admin = newAdmin;

        emit AdminChanged(old, newAdmin);
    }
}