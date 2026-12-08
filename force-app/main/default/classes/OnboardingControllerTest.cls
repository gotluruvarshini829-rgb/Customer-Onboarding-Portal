@IsTest
private class OnboardingControllerTest {

    @IsTest
    static void testGetProjects() {
        Test.startTest();
        List<Onboarding_Project__c> projects =
            OnboardingProjectController.getProjects();
        Test.stopTest();

        System.assertNotEquals(null, projects);
        System.assert(projects.size() <= 100);
    }

    @IsTest
    static void testGetPendingDocuments() {
        Test.startTest();
        List<Uploaded_Document__c> documents =
            OnboardingDocumentController.getPendingDocuments();
        Test.stopTest();

        System.assertNotEquals(null, documents);
        System.assert(documents.size() <= 100);
    }
}