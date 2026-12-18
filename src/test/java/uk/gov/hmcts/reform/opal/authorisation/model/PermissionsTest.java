package uk.gov.hmcts.reform.opal.authorisation.model;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.params.provider.Arguments.arguments;

import java.util.Arrays;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;
import uk.gov.hmcts.opal.common.user.authorisation.model.PermissionDescriptor;

class PermissionsTest {

    @ParameterizedTest(name = "{0}")
    @MethodSource("permissionDescriptions")
    void toPermissionOrNull_returnsPermissionForValidDescription(Permissions expected, String description) {
        assertEquals(expected, Permissions.toPermissionOrNull(description));
    }

    @Test
    void toPermissionOrNull_returnsPermissionForValidEnumName() {
        assertEquals(Permissions.ACCOUNT_ENQUIRY, Permissions.toPermissionOrNull(Permissions.ACCOUNT_ENQUIRY.name()));
    }

    @Test
    void toPermissionOrNull_returnsNullForInvalidDescription() {
        assertNull(Permissions.toPermissionOrNull("NOT_A_PERMISSION"));
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("permissionDetails")
    void permission_hasExpectedDescriptorAndUniqueId(Permissions permission, long id, String description) {
        assertEquals(id, permission.id);
        assertEquals(description, permission.description);
        assertEquals(permission, Permissions.toPermissionOrNull(description));
        assertEquals(permission, Permissions.toPermissionOrNull(permission.name()));
        assertEquals(1L, Arrays.stream(Permissions.values()).filter(candidate -> candidate.id == id).count());

        PermissionDescriptor descriptor = permission.getDescriptor();
        assertEquals(id, descriptor.getId());
        assertEquals(description, descriptor.getDescription());
    }

    private static Stream<Arguments> permissionDescriptions() {
        return Stream.of(
            arguments(Permissions.ACCOUNT_ENQUIRY, "Account Enquiry"),
            arguments(Permissions.PROCESS_AND_ALLOCATE_PAYMENTS, "Process and Allocate Payments"),
            arguments(Permissions.AUTO_ENFORCEMENT, "Auto Enforcement"),
            arguments(Permissions.VIEW_INTERFACE_FILES, "View Interface Files"),
            arguments(Permissions.CREATE_INTERFACE_FILES, "Create Interface Files"),
            arguments(Permissions.ACCOUNT_MAINTENANCE_MINOR_CREDITOR, "Account Maintenance - Minor Creditor"),
            arguments(Permissions.CREATE_MANAGE_DRAFT_CASEFILES, "Create and Manage Draft Casefiles"),
            arguments(Permissions.CHECK_VALIDATE_DRAFT_CASEFILES, "Check and validate draft Casefiles")
        );
    }

    private static Stream<Arguments> permissionDetails() {
        return Stream.of(
            arguments(Permissions.MANAGE_ALTERNATE_PAYMENT_REFERENCES, 24L, "Manage Alternate Payment References"),
            arguments(Permissions.VIEW_SUSPENSE_ITEMS, 25L, "View Suspense Items"),
            arguments(Permissions.MANAGE_SUSPENSE_ITEMS, 26L, "Manage Suspense Items"),
            arguments(Permissions.REVERSE_PAYMENT_REPORT, 28L, "Reversed Payments Report"),
            arguments(Permissions.WRITE_OFF, 29L, "Write Off")
        );
    }
}
