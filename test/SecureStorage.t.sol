// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.4 <0.9.0;

import {Test} from "forge-std/Test.sol";
import {SecureStorage} from "../src/SecureStorage.sol";
import {Ownable} from "../src/Ownable.sol";

contract SecureStorageTest is Test {
    uint8 private constant STORE_VALE = 10;
    uint8  private constant BOTTOM_THRSHD = 0;
    uint16 private constant TOP_THRSHD = 1001;
    SecureStorage private secureStorage;

    function setUp() public {
        secureStorage  = new SecureStorage();
    }

    function test_StoreAndRetrieveValue() public {
        secureStorage.store(STORE_VALE);
        uint storedValue = secureStorage.getMyRecord();
        assertEq(storedValue, STORE_VALE);

        address user2 = address(2);
        vm.startPrank(user2);
        secureStorage.store(15);
        uint storedValue2 = secureStorage.getMyRecord();
        assertEq(storedValue2, 15);
        vm.stopPrank();

        address user3 = address(3);
        vm.startPrank(user3);
        secureStorage.store(25);
        uint storedValue3 = secureStorage.getMyRecord();
        assertEq(storedValue3, 25);
    }

    function test_StoreAndEmmitEvent() public {
        vm.expectEmit(true, false, false, false);
        emit SecureStorage.ValueStored(address(this));
        secureStorage.store(STORE_VALE);
    }

    function test_StoreValueBelowThresholdReverts() public {
        vm.expectRevert("Value must be greater than 0");
        secureStorage.store(BOTTOM_THRSHD);
    }

    function test_StoreValueAboveTopThresholdReverts() public {
        vm.expectRevert();
        secureStorage.store(TOP_THRSHD);
    }

    function test_onlyOwnerCanReset() public {
        secureStorage.store(STORE_VALE);
        vm.prank(address(1));
        vm.expectRevert(abi.encodeWithSelector(
            Ownable.NotTheOwner.selector, "Not an owner"
        ));
        secureStorage.reset(address(1));
    }

    function test_AlreadyResetReverts() public {
        secureStorage.store(STORE_VALE);
        secureStorage.reset(address(this));
        vm.expectRevert("Nothing to reset");
        secureStorage.reset(address(this));
    }
}
