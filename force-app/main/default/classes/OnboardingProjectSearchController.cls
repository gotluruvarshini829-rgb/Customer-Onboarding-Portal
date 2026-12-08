public with sharing class OnboardingProjectSearchController {

    @AuraEnabled(cacheable=true)
    public static List<Onboarding_Project__c> searchProjects(String searchText) {

        if (String.isBlank(searchText)) {
            return new List<Onboarding_Project__c>();
        }

        String searchKey = '%' + searchText.trim() + '%';

        return [
            SELECT Id, Name, Project_Status__c,
                   Contract_Value__c, Priority__c, Risk_Level__c
            FROM Onboarding_Project__c
            WHERE Name LIKE :searchKey
            ORDER BY CreatedDate DESC
            LIMIT 50
        ];
    }
}