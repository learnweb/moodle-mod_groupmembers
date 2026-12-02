@mod @mod_groupmembers @groupmembers_visibility
Feature: Display group members according to the activity settings
  In order to find appropriate group members
  As a student
  I need the group members list to respect the group members settings

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category |
      | Course 1 | C1        | 0        |
    And the following "users" exist:
      | username | firstname | lastname | email                | idnumber |
      | teacher1 | Teacher   | 1        | teacher1@example.com | T1       |
      | student1 | Student   | 1        | student1@example.com | S1       |
      | student2 | Student   | 2        | student2@example.com | S2       |
      | student3 | Student   | 3        | student3@example.com | S3       |
      | student4 | Student   | 4        | student4@example.com | S4       |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
      | student2 | C1     | student        |
      | student3 | C1     | student        |
      | student4 | C1     | student        |
    And the following "groups" exist:
      | name      | course | idnumber |
      | Group 1   | C1     | G1       |
      | Group 2   | C1     | G2       |
      | Group 3   | C1     | G3       |
      | Group 4   | C1     | G4       |
    And the following "groupings" exist:
      | name       | course | idnumber |
      | Grouping 1 | C1     | GG1      |
      | Grouping 2 | C1     | GG2      |
    And the following "group members" exist:
      | user     | group  |
      | student1 | G1     |
      | student2 | G1     |
      | student2 | G2     |
      | student3 | G3     |
      | student3 | G4     |
    And the following "grouping groups" exist:
      | grouping | group |
      | GG1      | G1    |
      | GG1      | G2    |
      | GG2      | G2    |
      | GG2      | G4    |

  Scenario: A student without a group sees an explanatory message
    Given I log in as "teacher1"
    When I add a groupmembers activity to course "Course 1" section "1" and I fill the form with:
      | Name of members list | Members list   |
      | Grouping             | None           |
      | Show groups          | Only own group |
    And I log out
    And I log in as "student4"
    And I am on "Course 1" course homepage
    And I follow "Members list"
    Then I should see "You are currently not assigned to any group." in the "region-main" "region"
    And "Group 1" "heading" should not exist
    And "Group 2" "heading" should not exist
    And "Group 3" "heading" should not exist
    And "Group 4" "heading" should not exist

  Scenario Outline: Group visibility and grouping selection control the members list
    Given I log in as "teacher1"
    When I add a groupmembers activity to course "Course 1" section "1" and I fill the form with:
      | Name of members list | Members list |
      | Grouping             | <grouping>   |
      | Show groups          | <visibility> |
    And I log out
    And I log in as "student1"
    And I am on "Course 1" course homepage
    And I follow "Members list"
    Then "Group 1" "heading" should exist
    And I should see "Student 1" in the "region-main" "region"
    And I should see "Student 2" in the "region-main" "region"
    And I <group1> see "Group 2" in the "region-main" "region"
    And I <group2> see "Group 3" in the "region-main" "region"
    And I <group2> see "Student 3" in the "region-main" "region"
    And I <group4> see "Group 4" in the "region-main" "region"

    Examples:
      | visibility             | grouping   | group1     | group2     | group4     |
      | All groups of grouping | None       | should     | should     | should     |
      | Only own group         | None       | should not | should not | should not |
      | All groups of grouping | Grouping 1 | should     | should not | should not |
      | Only own group         | Grouping 1 | should not | should not | should not |

  Scenario: If a student is a member of 2 groups, both groups get shown for the setting 'only own groups'
    Given I log in as "teacher1"
    When I add a groupmembers activity to course "Course 1" section "1" and I fill the form with:
      | Name of members list | Members list   |
      | Grouping             | None           |
      | Show groups          | Only own group |
    And I log out
    Given I log in as "student3"
    And I am on "Course 1" course homepage
    And I follow "Members list"
    Then "Group 3" "heading" should exist
    And "Group 4" "heading" should exist
    And I should see "Group 4" in the "region-main" "region"
    And I should not see "Group 1" in the "region-main" "region"
    And I should not see "Group 2" in the "region-main" "region"

  Scenario: Own groups should be filtered by grouping
    Given I log in as "teacher1"
    When I add a groupmembers activity to course "Course 1" section "1" and I fill the form with:
      | Name of members list | Members list   |
      | Grouping             | Grouping 2     |
      | Show groups          | Only own group |
    And I log out
    Given I log in as "student3"
    And I am on "Course 1" course homepage
    And I follow "Members list"
    Then "Group 4" "heading" should exist
    And I should not see "Group 3" in the "region-main" "region"
    And I should not see "Group 1" in the "region-main" "region"
    And I should not see "Group 2" in the "region-main" "region"

  Scenario: All groups of grouping should appear when set to 'all groups of grouping'
    Given I log in as "teacher1"
    When I add a groupmembers activity to course "Course 1" section "1" and I fill the form with:
      | Name of members list | Members list        |
      | Grouping             | Grouping 2          |
      | Show groups          | All groups of group |
    And I log out
    Given I log in as "student3"
    And I am on "Course 1" course homepage
    And I follow "Members list"
    Then "Group 2" "heading" should exist
    And "Group 4" "heading" should exist
    And I should not see "Group 3" in the "region-main" "region"
    And I should not see "Group 1" in the "region-main" "region"
    And I should see "Group 4" in the "region-main" "region"

  Scenario: A student has no own groups within the selected grouping
    Given I log in as "teacher1"
    When I add a groupmembers activity to course "Course 1" section "1" and I fill the form with:
      | Name of members list | Members list   |
      | Grouping             | Grouping 2     |
      | Show groups          | Only own group |
    And I log out
    Given I log in as "student1"
    And I am on "Course 1" course homepage
    And I follow "Members list"
    Then I should see "You are currently not assigned to any group." in the "region-main" "region"
    And I should not see "Group 1" in the "region-main" "region"
    And I should not see "Group 2" in the "region-main" "region"
    And I should not see "Group 3" in the "region-main" "region"
    And I should not see "Group 4" in the "region-main" "region"

  Scenario: A student without membership can see all groups
    Given I log in as "teacher1"
    When I add a groupmembers activity to course "Course 1" section "1" and I fill the form with:
      | Name of members list | Members list           |
      | Grouping             | None                   |
      | Show groups          | All groups of grouping |
    And I log out
    Given I log in as "student4"
    And I am on "Course 1" course homepage
    And I follow "Members list"
    Then "Group 1" "heading" should exist
    And "Group 2" "heading" should exist
    And "Group 3" "heading" should exist
    And "Group 4" "heading" should exist
    And I should see "Student 1" in the "region-main" "region"
    And I should see "Student 2" in the "region-main" "region"
    And I should see "Student 3" in the "region-main" "region"

  Scenario: An empty grouping shows and explanatory message
    Given the following "groupings" exist:
      | name           | course | idnumber |
      | Empty grouping | C1     | EMPTY    |
    And I log in as "teacher1"
    When I add a groupmembers activity to course "Course 1" section "1" and I fill the form with:
      | Name of members list | Members list           |
      | Grouping             | Empty grouping         |
      | Show groups          | All groups of grouping |
    And I log out
    And I log in as "student1"
    And I am on "Course 1" course homepage
    And I follow "Members list"
    Then I should see "There are currently no groups to be displayed." in the "region-main" "region"
    And "Group 1" "heading" should not exist
    And "Group 2" "heading" should not exist
    And "Group 3" "heading" should not exist
    And "Group 4" "heading" should not exist

