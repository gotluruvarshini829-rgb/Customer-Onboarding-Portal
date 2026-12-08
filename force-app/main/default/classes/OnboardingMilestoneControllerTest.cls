@IsTest
private class OnboardingMilestoneControllerTest {

    @IsTest
    static void testGetMilestones() {
        Test.startTest();

        List<Onboarding_Milestone__c> milestones =
            OnboardingMilestoneController.getMilestones(null);

        Test.stopTest();

        System.assertNotEquals(null, milestones);
    }
}