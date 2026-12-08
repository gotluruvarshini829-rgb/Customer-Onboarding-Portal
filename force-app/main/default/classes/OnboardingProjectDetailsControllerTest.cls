@IsTest
private class OnboardingProjectDetailsControllerTest {

    @IsTest
    static void testNullProjectId() {
        Onboarding_Project__c result =
            OnboardingProjectDetailsController.getProjectDetails(null);

        System.assertEquals(null, result);
    }

    @IsTest
    static void testGetProjectDetails() {
        Onboarding_Project__c project =
            new Onboarding_Project__c(
                Project_Name__c = 'Coverage Test Project',
                Start_Date__c = Date.today(),
                Contract_Value__c = 100000,
                Project_Status__c = 'Draft',
                Priority__c = 'Medium',
                Risk_Level__c = 'Low',
                Onboarding_Type__c = 'Standard'
            );

        insert project;

        Test.startTest();
        Onboarding_Project__c result =
            OnboardingProjectDetailsController.getProjectDetails(project.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(100000, result.Contract_Value__c);
        System.assertEquals('Draft', result.Project_Status__c);
    }
}