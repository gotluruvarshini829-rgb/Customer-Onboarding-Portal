@IsTest
private class DocumentVerificationControllerTest {

    @testSetup
    static void setupTestData() {

        Onboarding_Project__c project = new Onboarding_Project__c(
            Start_Date__c = Date.today(),
            Contract_Value__c = 100000
        );
        insert project;

        Document_Request__c request = new Document_Request__c(
            Onboarding_Project__c = project.Id,
            Document_Name__c = 'Identity Proof'
        );
        insert request;

        Uploaded_Document__c documentRecord =
            new Uploaded_Document__c(
                Document_Request__c = request.Id,
                File_Name__c = 'Test_ID.pdf',
                Document_Type__c = 'Identity Document'
            );
        insert documentRecord;
    }

    private static Id getDocumentId() {
        return [
            SELECT Id
            FROM Uploaded_Document__c
            LIMIT 1
        ].Id;
    }

    @IsTest
    static void testVerifiedDocument() {

        Id documentId = getDocumentId();

        Test.startTest();
        DocumentVerificationController.updateVerification(
            documentId,
            'Verified',
            'Documents checked successfully'
        );
        Test.stopTest();

        Uploaded_Document__c result = [
            SELECT Verification_Status__c,
                   Verification_Comments__c,
                   Verified_By__c,
                   Verification_Date__c
            FROM Uploaded_Document__c
            WHERE Id = :documentId
        ];

        System.assertEquals('Verified', result.Verification_Status__c);
        System.assertEquals(
            'Documents checked successfully',
            result.Verification_Comments__c
        );
        System.assertEquals(UserInfo.getUserId(), result.Verified_By__c);
        System.assertEquals(Date.today(), result.Verification_Date__c);
    }

    @IsTest
    static void testRejectedDocument() {

        Id documentId = getDocumentId();

        Test.startTest();
        DocumentVerificationController.updateVerification(
            documentId,
            'Rejected',
            'Document details are incorrect'
        );
        Test.stopTest();

        Uploaded_Document__c result = [
            SELECT Verification_Status__c,
                   Verification_Comments__c
            FROM Uploaded_Document__c
            WHERE Id = :documentId
        ];

        System.assertEquals('Rejected', result.Verification_Status__c);
        System.assertEquals(
            'Document details are incorrect',
            result.Verification_Comments__c
        );
    }

    @IsTest
    static void testInvalidDecision() {

        Test.startTest();

        try {
            DocumentVerificationController.updateVerification(
                getDocumentId(),
                'Pending',
                'Invalid decision'
            );
            System.assert(false, 'Expected an exception.');
        } catch (AuraHandledException e) {
            System.assert(true);
        }

        Test.stopTest();
    }

    @IsTest
    static void testNullDocumentId() {

        Test.startTest();

        try {
            DocumentVerificationController.updateVerification(
                null,
                'Verified',
                'Test verification'
            );
            System.assert(false, 'Expected an exception.');
        } catch (AuraHandledException e) {
            System.assert(true);
        }

        Test.stopTest();
    }
}