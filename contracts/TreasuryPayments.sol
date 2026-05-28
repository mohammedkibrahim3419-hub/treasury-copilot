// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
    function allowance(address owner, address spender) external view returns (uint256);
}

contract TreasuryPayments {
    address public owner;
    IERC20  public usdc;
    uint256 public invoiceCount;

    enum Status { Pending, Approved, Paid, Cancelled }

    struct Invoice {
        uint256 id;
        address payer;
        address recipient;
        uint256 amount;
        string  description;
        Status  status;
        uint256 createdAt;
        uint256 paidAt;
    }

    mapping(uint256 => Invoice) public invoices;
    mapping(address => uint256[]) public invoicesByPayer;

    event InvoiceCreated(uint256 indexed id, address indexed payer, address indexed recipient, uint256 amount);
    event InvoiceApproved(uint256 indexed id);
    event InvoicePaid(uint256 indexed id, uint256 paidAt);
    event InvoiceCancelled(uint256 indexed id);

    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    modifier invoiceExists(uint256 _id) { require(_id > 0 && _id <= invoiceCount, "Not found"); _; }

    constructor(address _usdc) {
        owner = msg.sender;
        usdc  = IERC20(_usdc);
    }

    function createInvoice(address _recipient, uint256 _amount, string calldata _description) external returns (uint256) {
        require(_recipient != address(0), "Invalid recipient");
        require(_amount > 0, "Amount must be > 0");
        invoiceCount++;
        invoices[invoiceCount] = Invoice(invoiceCount, msg.sender, _recipient, _amount, _description, Status.Pending, block.timestamp, 0);
        invoicesByPayer[msg.sender].push(invoiceCount);
        emit InvoiceCreated(invoiceCount, msg.sender, _recipient, _amount);
        return invoiceCount;
    }

    function approveInvoice(uint256 _id) external invoiceExists(_id) {
        Invoice storage inv = invoices[_id];
        require(msg.sender == inv.payer || msg.sender == owner, "Not authorised");
        require(inv.status == Status.Pending, "Not pending");
        inv.status = Status.Approved;
        emit InvoiceApproved(_id);
    }

    function payInvoice(uint256 _id) external invoiceExists(_id) {
        Invoice storage inv = invoices[_id];
        require(msg.sender == inv.payer || msg.sender == owner, "Not authorised");
        require(inv.status == Status.Approved, "Not approved");
        require(usdc.allowance(msg.sender, address(this)) >= inv.amount, "Insufficient allowance");
        inv.status = Status.Paid;
        inv.paidAt = block.timestamp;
        require(usdc.transferFrom(msg.sender, inv.recipient, inv.amount), "Transfer failed");
        emit InvoicePaid(_id, block.timestamp);
    }

    function cancelInvoice(uint256 _id) external invoiceExists(_id) {
        Invoice storage inv = invoices[_id];
        require(msg.sender == inv.payer || msg.sender == owner, "Not authorised");
        require(inv.status == Status.Pending || inv.status == Status.Approved, "Cannot cancel");
        inv.status = Status.Cancelled;
        emit InvoiceCancelled(_id);
    }

    function getInvoice(uint256 _id) external view invoiceExists(_id) returns (Invoice memory) {
        return invoices[_id];
    }

    function getMyInvoices() external view returns (uint256[] memory) {
        return invoicesByPayer[msg.sender];
    }
}
