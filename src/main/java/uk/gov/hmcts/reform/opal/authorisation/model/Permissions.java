package uk.gov.hmcts.reform.opal.authorisation.model;

import lombok.extern.slf4j.Slf4j;
import uk.gov.hmcts.opal.common.user.authorisation.model.PermissionDescriptor;

@Slf4j
public enum Permissions {
    CREATE_MANAGE_DRAFT_ACCOUNTS(1, "Create and Manage Draft Accounts"),
    ACCOUNT_ENQUIRY_NOTES(2, "Account Enquiry - Account Notes"),
    ACCOUNT_ENQUIRY(3, "Account Enquiry"),
    COLLECTION_ORDER(4, "Collection Order"),
    CHECK_VALIDATE_DRAFT_ACCOUNTS(5, "Check and Validate Draft Accounts"),
    SEARCH_AND_VIEW_ACCOUNTS(6, "Search and view accounts"),
    ACCOUNT_MAINTENANCE(7, "Account Maintenance"),
    ADD_ACCOUNT_ACTIVITY_NOTES(8, "Add Account Activity Notes"),
    AMEND_PAYMENT_TERMS(9, "Amend Payment Terms"),
    ENTER_ENFORCEMENT(10, "Enter Enforcement"),
    VIEW_CREDITOR_BACS(11, "View Creditor BACS"),
    ADD_AND_REMOVE_PAYMENT_HOLD(12, "Add and Remove payment hold"),
    CONSOLIDATE(13, "Consolidate"),
    OPERATIONAL_REPORT_BY_ENFORCEMENT(14, "Operational report by enforcement"),
    OPERATIONAL_REPORT_BY_PAYMENTS(15, "Operational report by payments"),
    PROCESS_AND_ALLOCATE_PAYMENTS(16, "Process and Allocate Payments"),
    AUTO_ENFORCEMENT(17, "Auto Enforcement"),
    VIEW_INTERFACE_FILES(18, "View Interface Files"),
    CREATE_INTERFACE_FILES(19, "Create Interface Files"),
    ACCOUNT_MAINTENANCE_MINOR_CREDITOR(20, "Account Maintenance - Minor Creditor"),
    CREATE_MANAGE_DRAFT_CASEFILES(21, "Create and Manage Draft Casefiles"),
    CHECK_VALIDATE_DRAFT_CASEFILES(22, "Check and validate draft Casefiles"),
    PUBLISH_FIXED_PENALTIES(23, "Publish Fixed Penalties"),
    MANAGE_ALTERNATE_PAYMENT_REFERENCES(24, "Manage Alternate Payment References"),
    VIEW_SUSPENSE_ITEMS(25, "View Suspense Items"),
    MANAGE_SUSPENSE_ITEMS(26, "Manage Suspense Items"),
    UPLOAD_VARIANT_BANKING_FILES(27, "Upload Variant Banking Files"),
    WRITE_OFF(29L, "Write Off"),
    RM_SEARCH_AND_VIEW_ACCOUNTS(30L, "RM Search and View"),
    RM_ACCOUNT_MAINTENANCE(31L, "RM Account Maintenance"),
    RM_ADD_ACCOUNT_NOTES(32L, "RM Add Account Notes"),
    RM_VIEW_CREDITOR_BANK_DETAILS(33L, "RM View Creditor Bank Details"),
    DOWNLOAD_DOCUMENTS(34L, "Download Documents"),
    GENERATE_STANDARD_LETTER(35L, "Generate Standard Letter");

    public final long id;

    public final String description;

    Permissions(long id, String description) {
        this.id = id;
        this.description = description;
    }

    public PermissionDescriptor getDescriptor() {
        return new PermissionDescriptor() {
            @Override
            public long getId() {
                return id;
            }

            @Override
            public String getDescription() {
                return description;
            }
        };
    }

    public static Permissions toPermissionOrNull(String functionDescription) {
        for (Permissions permission : Permissions.values()) {
            if (permission.description.equals(functionDescription) || permission.name().equals(functionDescription)) {
                return permission;
            }
        }
        log.error("Permission could not be mapped: {}", functionDescription);
        return null;
    }
}
