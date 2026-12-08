@IsTest
private class OnboardingProjectTriggerTest {

    private static Onboarding_Project__c createProject() {
        Onboarding_Project__c project = new Onboarding_Project__c(
            Project_Name__c = 'Trigger Coverage Test',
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
    static void testValidProjectInsertAndUpdate() {
        Onboarding_Project__c project = createProject();

        project.Contract_Value__c = 200000;
        project.Target_Completion_Date__c = Date.today().addDays(30);
        project.Actual_Completion_Date__c = Date.today().addDays(10);

        Test.startTest();
        update project;
        Test.stopTest();

        System.assertEquals(200000, [
            SELECT Contract_Value__c
            FROM Onboarding_Project__c
            WHERE Id = :project.Id
        ].Contract_Value__c);
    }

    @IsTest
    static void testNegativeContractValue() {
        Onboarding_Project__c project = createProject();

        project.Contract_Value__c = -100;

        try {
            update project;
            System.assert(false, 'Negative contract value should be rejected.');
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains('Contract Value cannot be negative.')
            );
        }
    }

    @IsTest
    static void testInvalidTargetCompletionDate() {
        Onboarding_Project__c project = createProject();

        project.Target_Completion_Date__c = Date.today().addDays(-5);

        try {
            update project;
            System.assert(
                false,
                'Target date earlier than start date should be rejected.'
            );
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains(
                    'Target Completion Date cannot be earlier than Start Date.'
                )
            );
        }
    }

    @IsTest
    static void testInvalidActualCompletionDate() {
        Onboarding_Project__c project = createProject();

        project.Actual_Completion_Date__c = Date.today().addDays(-5);

        try {
            update project;
            System.assert(
                false,
                'Actual date earlier than start date should be rejected.'
            );
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains(
                    'Actual Completion Date cannot be earlier than Start Date.'
                )
            );
        }
    }
}