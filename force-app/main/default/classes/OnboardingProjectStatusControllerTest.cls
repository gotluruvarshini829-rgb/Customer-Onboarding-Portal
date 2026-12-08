@IsTest
private class OnboardingProjectStatusControllerTest {

    private static Onboarding_Project__c createProject() {
        Onboarding_Project__c project = new Onboarding_Project__c(
            Project_Name__c = 'Status Coverage Test',
            Start_Date__c = Date.today(),
            Contract_Value__c = 100000,
            Project_Status__c = 'Draft',
            Priority__c = 'Medium',
            Risk_Level__c = 'Low',
            Onboarding_Type__c = 'Standard'
        );
        insert project;
        return project;
    }

    @IsTest
    static void testNullProjectId() {
        try {
            OnboardingProjectStatusController.updateProjectStatus(
                null, 'Approved'
            );
            System.assert(false, 'Expected an exception.');
        } catch (AuraHandledException e) {
            System.assert(true);
        }
    }

    @IsTest
    static void testInvalidStatus() {
        Onboarding_Project__c project = createProject();

        try {
            OnboardingProjectStatusController.updateProjectStatus(
                project.Id, 'Invalid Status'
            );
            System.assert(false, 'Expected an exception.');
        } catch (AuraHandledException e) {
            System.assert(true);
        }
    }

    @IsTest
    static void testValidStatusUpdate() {
        Onboarding_Project__c project = createProject();

        Test.startTest();
        OnboardingProjectStatusController.updateProjectStatus(
            project.Id, 'Approved'
        );
        Test.stopTest();

        Onboarding_Project__c updatedProject = [
            SELECT Project_Status__c
            FROM Onboarding_Project__c
            WHERE Id = :project.Id
        ];

        System.assertEquals(
            'Approved',
            updatedProject.Project_Status__c
        );
    }
}