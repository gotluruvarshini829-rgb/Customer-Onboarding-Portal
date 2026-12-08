public with sharing class OnboardingProjectHealthController {

    @AuraEnabled(cacheable=true)
    public static List<Onboarding_Project__c> getAtRiskProjects() {
        return [
            SELECT Id, Name, Project_Status__c,
                   Risk_Level__c, Priority__c,
                   Contract_Value__c
            FROM Onboarding_Project__c
            WHERE Risk_Level__c = 'High'
            ORDER BY CreatedDate DESC
            LIMIT 100
        ];
    }
}