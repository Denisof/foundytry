// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.4 <0.9.0;

import {Ownable} from "./Ownable.sol";

contract SecureStorage is Ownable {

    uint public constant BELOW_THRESHOLD = 0;

    uint public constant TOP_THRESHOLD = 1000;

    mapping (address => Record) private records;

    string private version;

    event ValueStored(address indexed user);

    struct Record {
        uint value;
        address createdBy;
    }

    error BelowBottonThreshold(string msg);

    error NothingToReset(string msg, address user);

    modifier storable(uint value) {
        _storable(value);
        _;
    }

    function store(uint value) external storable(value) {
        records[msg.sender] = Record({value: value, createdBy: msg.sender});
        emit ValueStored(msg.sender);
    }

    function getVersion() external view returns(string memory) {
        return version;
    }

    function getMyRecord() public view returns (uint ) {
        return records[msg.sender].value;
    }

    function setVersion(string memory newVersion) external onlyOwner {
        version = newVersion;
    }

    function reset(address user) external onlyOwner {
        Record memory currentRec = records[user];
        if (currentRec.value == 0) {
            revert("Nothing to reset");
        }
        delete records[user];
    }

    function _storable(uint value) internal pure  {
        require(value > BELOW_THRESHOLD, "Value must be greater than 0");
        assert(value <= TOP_THRESHOLD);
    }
}
