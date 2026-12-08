@IsTest
private class OnboardingProjectSearchControllerTest {

    @IsTest
    static void testBlankSearch() {
        List<Onboarding_Project__c> results =
            OnboardingProjectSearchController.searchProjects('');
        System.assertEquals(0, results.size());
    }

    @IsTest
    static void testSearchWithText() {
        List<Onboarding_Project__c> results =
            OnboardingProjectSearchController.searchProjects('ABC');
        System.assertNotEquals(null, results);
    }
}