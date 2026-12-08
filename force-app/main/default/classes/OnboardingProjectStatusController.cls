public with sharing class OnboardingProjectStatusController {

    @AuraEnabled
    public static void updateProjectStatus(
        Id projectId,
        String newStatus
    ) {
        if (projectId == null) {
            throw new AuraHandledException(
                'Project ID is required.'
            );
        }

        Set<String> validStatuses = new Set<String>{
            'Draft',
            'Initiated',
            'Documents Pending',
            'Under Review',
            'Approved',
            'Completed',
            'On Hold',
            'Cancelled',
            'Rejected'
        };

        if (String.isBlank(newStatus) ||
            !validStatuses.contains(newStatus)) {

            throw new AuraHandledException(
                'Invalid project status. Select a valid status.'
            );
        }

        List<Onboarding_Project__c> projects = [
            SELECT Id, Project_Status__c
            FROM Onboarding_Project__c
            WHERE Id = :projectId
            LIMIT 1
        ];

        if (projects.isEmpty()) {
            throw new AuraHandledException(
                'Project record was not found.'
            );
        }

        projects[0].Project_Status__c = newStatus;
        update projects[0];
    }
}