package uk.gov.hmcts.opal.steps;

import static org.assertj.core.api.Assertions.assertThat;

import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import net.serenitybdd.core.Serenity;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;
import uk.gov.hmcts.opal.actions.GetUserState;
import uk.gov.hmcts.opal.utils.TestHttpClient.TestHttpResponse;

import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;
import java.util.stream.StreamSupport;

/**
 * Defines API steps for Fines business unit permissions in V2 user state.
 */
public class UserStatePermissionsStepDef extends BaseStepDef {

    private static final long WRITE_OFF_PERMISSION_ID = 28L;

    /**
     * Calls the V2 endpoint for the authenticated user.
     */
    @When("I fetch the current V2 user state")
    public void fetchCurrentUserStateV2() {
        GetUserState.getUserStateV2(getTestUrl());
    }

    @When("I fetch the current V2 user state after sign-in")
    public void fetchCurrentUserStateV2AfterLogin() {
        GetUserState.getUserStateV2AfterLogin(getTestUrl());
    }

    @Then("The user state includes business unit {int}")
    public void userStateIncludesBusinessUnit(int businessUnitId) {
        assertThat(finesBusinessUnits())
            .as("Fines business units in user state")
            .extracting(unit -> unit.path("business_unit_id").asInt())
            .contains(businessUnitId);
    }

    @Then("The user state contains Write Off in business unit {int}")
    public void userStateContainsWriteOffIn(int businessUnitId) {
        assertPermissionInBusinessUnit(WRITE_OFF_PERMISSION_ID, "Write Off", businessUnitId);
    }

    @Then("The user state has no Write Off in any Fines business unit other than {int}")
    public void userStateHasNoWriteOffOutside(int businessUnitId) {
        assertThat(businessUnitsWithWriteOff(finesBusinessUnits()))
            .as("Unexpected Write Off grants outside business unit %s", businessUnitId)
            .filteredOn(grantedBusinessUnitId -> grantedBusinessUnitId != businessUnitId)
            .isEmpty();
    }

    @Then("The user state shows Fines membership and no Write Off permission")
    public void userStateShowsFinesMembershipAndNoWriteOff() {
        List<JsonNode> businessUnits = finesBusinessUnits();
        assertThat(businessUnits).as("Fines business unit membership").isNotEmpty();
        assertThat(businessUnitsWithWriteOff(businessUnits)).as("Fines business units with Write Off").isEmpty();
    }

    /**
     * Checks that a permission ID and description occur together in the specified business unit.
     *
     * @param permissionId expected permission ID.
     * @param description expected permission description.
     * @param businessUnitId business unit containing the permission.
     */
    @Then("The user state contains permission {int} named {string} in business unit {int}")
    public void userStateContainsPermission(int permissionId, String description, int businessUnitId) {
        assertPermissionInBusinessUnit(permissionId, description, businessUnitId);
    }

    private void assertPermissionInBusinessUnit(long permissionId, String description, int businessUnitId) {
        assertThat(finesBusinessUnits())
            .as("Business unit %s in user state", businessUnitId)
            .filteredOn(unit -> unit.path("business_unit_id").asInt() == businessUnitId)
            .singleElement()
            .satisfies(unit -> assertThat(permissionsOf(unit))
                .as("Permission %s (%s) in business unit %s", permissionId, description, businessUnitId)
                .anySatisfy(permission -> {
                    assertThat(permission.path("permission_id").asLong()).isEqualTo(permissionId);
                    assertThat(permission.path("permission_name").asString()).isEqualTo(description);
                }));
    }

    private List<JsonNode> finesBusinessUnits() {
        TestHttpResponse response = Serenity.sessionVariableCalled("LAST_RESPONSE");
        JsonNode businessUnits = new ObjectMapper().readTree(response.body())
            .at("/domains/fines/business_unit_users");
        assertThat(businessUnits.isArray()).as("Fines business unit users").isTrue();
        return StreamSupport.stream(businessUnits.spliterator(), false).toList();
    }

    private List<JsonNode> permissionsOf(JsonNode businessUnit) {
        JsonNode permissions = businessUnit.path("permissions");
        assertThat(permissions.isArray())
            .as("Permissions for business unit %s", businessUnit.path("business_unit_id"))
            .isTrue();
        return StreamSupport.stream(permissions.spliterator(), false).toList();
    }

    private Set<Integer> businessUnitsWithWriteOff(List<JsonNode> businessUnits) {
        return businessUnits.stream()
            .filter(unit -> permissionsOf(unit).stream()
                .anyMatch(permission -> permission.path("permission_id").asLong() == WRITE_OFF_PERMISSION_ID))
            .map(unit -> unit.path("business_unit_id").asInt())
            .collect(Collectors.toSet());
    }
}
