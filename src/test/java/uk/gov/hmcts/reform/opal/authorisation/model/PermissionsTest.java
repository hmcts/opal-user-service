package uk.gov.hmcts.reform.opal.authorisation.model;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;

import java.util.Arrays;
import org.junit.jupiter.api.Test;

class PermissionsTest {

    @Test
    void toPermissionOrNull_returnsPermissionForValidDescription() {
        Permissions permission = Permissions.toPermissionOrNull(Permissions.ACCOUNT_ENQUIRY.description);
        assertEquals(Permissions.ACCOUNT_ENQUIRY, permission);
    }

    @Test
    void toPermissionOrNull_returnsPermissionForValidEnumName() {
        Permissions permission = Permissions.toPermissionOrNull(Permissions.ACCOUNT_ENQUIRY.name());
        assertEquals(Permissions.ACCOUNT_ENQUIRY, permission);
    }

    @Test
    void toPermissionOrNull_returnsProcessAndAllocatePaymentsPermission() {
        Permissions permission = Permissions.toPermissionOrNull("Process and Allocate Payments");
        assertEquals(Permissions.PROCESS_AND_ALLOCATE_PAYMENTS, permission);
    }

    @Test
    void toPermissionOrNull_returnsAutoEnforcementPermission() {
        Permissions permission = Permissions.toPermissionOrNull("Auto Enforcement");
        assertEquals(Permissions.AUTO_ENFORCEMENT, permission);
    }

    @Test
    void toPermissionOrNull_returnsViewInterfaceFilesPermission() {
        Permissions permission = Permissions.toPermissionOrNull("View Interface Files");
        assertEquals(Permissions.VIEW_INTERFACE_FILES, permission);
    }

    @Test
    void toPermissionOrNull_returnsCreateInterfaceFilesPermission() {
        Permissions permission = Permissions.toPermissionOrNull("Create Interface Files");
        assertEquals(Permissions.CREATE_INTERFACE_FILES, permission);
    }

    @Test
    void toPermissionOrNull_returnsAccountMaintenanceMinorCreditorPermission() {
        Permissions permission = Permissions.toPermissionOrNull("Account Maintenance - Minor Creditor");
        assertEquals(Permissions.ACCOUNT_MAINTENANCE_MINOR_CREDITOR, permission);
    }

    @Test
    void toPermissionOrNull_returnsDraftCasefileCreatorPermission() {
        Permissions permission = Permissions.toPermissionOrNull("Create and Manage Draft Casefiles");
        assertEquals(Permissions.CREATE_MANAGE_DRAFT_CASEFILES, permission);
    }

    @Test
    void toPermissionOrNull_returnsDraftCasefileCheckerPermission() {
        Permissions permission = Permissions.toPermissionOrNull("Check and validate draft Casefiles");
        assertEquals(Permissions.CHECK_VALIDATE_DRAFT_CASEFILES, permission);
    }

    @Test
    void suspensePermissions_haveExpectedDescriptorsAndCanBeResolved() {
        assertPermission(Permissions.VIEW_SUSPENSE_ITEMS, 25L, "View Suspense Items");
        assertPermission(Permissions.MANAGE_SUSPENSE_ITEMS, 26L, "Manage Suspense Items");
    }

    @Test
    void alternatePaymentReferences_hasExpectedDescriptorAndCanBeResolved() {
        assertPermission(Permissions.MANAGE_ALTERNATE_PAYMENT_REFERENCES, 24L,
            "Manage Alternate Payment References");
    }

    @Test
    void roleMapping_hasExpectedDescriptorAndUniqueId() {
        assertPermission(Permissions.ROLE_MAPPING, 35L, "Role Mapping");
        assertEquals(1L, Arrays.stream(Permissions.values()).filter(permission -> permission.id == 35L).count());
    }

    @Test
    void writeOff_hasExpectedDescriptorAndUniqueId() {
        Permissions writeOff = Permissions.toPermissionOrNull("WRITE_OFF");

        assertNotNull(writeOff);
        assertPermission(writeOff, 29L, "Write Off");
        assertEquals(1L, Arrays.stream(Permissions.values()).filter(permission -> permission.id == 29L).count());
    }

    @Test
    void toPermissionOrNull_returnsNullForInvalidDescription() {
        Permissions permission = Permissions.toPermissionOrNull("NOT_A_PERMISSION");
        assertNull(permission);
    }

    private void assertPermission(Permissions permission, long expectedId, String expectedDescription) {
        assertEquals(expectedId, permission.id);
        assertEquals(expectedDescription, permission.description);
        assertEquals(permission, Permissions.toPermissionOrNull(expectedDescription));
        assertEquals(permission, Permissions.toPermissionOrNull(permission.name()));
        assertEquals(expectedId, permission.getDescriptor().getId());
        assertEquals(expectedDescription, permission.getDescriptor().getDescription());
    }
}
