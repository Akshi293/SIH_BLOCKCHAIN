// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract AccessControl{
    address public owner;
    enum Role{
        None,
        Owner,
        Issuer
    }

    mapping(address=>Role) public roles;
    constructor(){
        owner= msg.sender;
        roles[msg.sender]=Role.Owner;
    }

    modifier onlyOwner(){
        require(roles[msg.sender]==Role.Owner, "AccessControl : Caller is not the owner");
        _;
    }

    modifier onlyIssuer(){
                require(roles[msg.sender]==Role.Issuer, "AccessControl : Caller is not an issuer");
        _;

    }

    event RoleGranted(address indexed account, Role indexed role);
    event RoleRevoked(address indexed account, Role indexed role);

    function addIssuer( address _account) external onlyOwner{
        require (_account !=address(0),"AccessControl: Invalid Address");
        require( roles[_account]==Role.None,"AccessControl: Account already has a role");
        roles[_account] = Role.Issuer;
        emit RoleGranted(_account, Role.Issuer);
    }

    function revokeIssuer(address _account) external onlyOwner {
        require(roles[_account]==Role.Issuer, "AccessControl: Account is not an issuer");
        roles[_account] = Role.None;
        emit RoleRevoked(_account, Role.Issuer);
    }
}