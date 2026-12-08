public with sharing class OnboardingProjectController {

    @AuraEnabled(cacheable=true)
    public static List<Onboarding_Project__c> getProjects() {
        return [
            SELECT Id,
                   Name,
                   Contract_Value__c,
                   Project_Status__c,
                   Priority__c,
                   Risk_Level__c
            FROM Onboarding_Project__c
            ORDER BY CreatedDate DESC
            LIMIT 100
        ];
    }
}