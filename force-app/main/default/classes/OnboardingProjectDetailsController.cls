public with sharing class OnboardingProjectDetailsController {

    @AuraEnabled(cacheable=true)
    public static Onboarding_Project__c getProjectDetails(Id projectId) {

        if (projectId == null) {
            return null;
        }

        return [
            SELECT Id, Name, Contract_Value__c,
                   Project_Status__c, Priority__c, Risk_Level__c
            FROM Onboarding_Project__c
            WHERE Id = :projectId
            LIMIT 1
        ];
    }
}