@Opal @JIRA-STORY:PO-12521 @JIRA-EPIC:PO-12491
Feature: Write Off permission in user state

  Scenario: Return Write Off only in the granted business unit
    Given I am testing as the "opal-test-10@dev.platform.hmcts.net" user
    When I fetch the current V2 user state after sign-in
    Then The response returns the status code 200
    And The user state includes business unit 73
    And The user state includes business unit 77
    And The user state contains Write Off in business unit 77
    And The user state has no Write Off in any Fines business unit other than 77

  Scenario: Leave Write Off absent without any grant
    Given I am testing as the "opal-test-11@dev.platform.hmcts.net" user
    When I fetch the current V2 user state after sign-in
    Then The response returns the status code 200
    And The user state shows Fines membership and no Write Off permission
