@IsTest
private class OnboardingProjectHealthControllerTest {
    @IsTest
    static void testGetAtRiskProjects() {
        Test.startTest();
        List<Onboarding_Project__c> projects =
            OnboardingProjectHealthController.getAtRiskProjects();
        Test.stopTest();

        System.assertNotEquals(null, projects);
        System.assert(projects.size() <= 100);
    }
}