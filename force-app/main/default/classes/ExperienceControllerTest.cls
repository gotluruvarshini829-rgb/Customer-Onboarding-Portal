@IsTest
private class ExperienceControllerTest {

    private static final Datetime REFERENCE_DATETIME =
        Datetime.newInstance(2024, 7, 19, 11, 0, 0);

    @testSetup
    static void setup() {
        List<Experience__c> experiences = new List<Experience__c>{
            new Experience__c(
                Name = 'xp1',
                Type__c = 'Cultural Tours & Workshops'
            ),
            new Experience__c(
                Name = 'xp2',
                Type__c = 'Nightlife & Entertainment'
            )
        };

        insert experiences;

        List<Session__c> sessions = new List<Session__c>{
            new Session__c(
                Experience__c = experiences[0].Id,
                Date__c = REFERENCE_DATETIME.date(),
                Start_Time__c = REFERENCE_DATETIME.time()
            ),
            new Session__c(
                Experience__c = experiences[0].Id,
                Date__c = REFERENCE_DATETIME.date(),
                Start_Time__c = REFERENCE_DATETIME.addHours(-2).time()
            ),
            new Session__c(
                Experience__c = experiences[1].Id,
                Date__c = REFERENCE_DATETIME.date(),
                Start_Time__c = REFERENCE_DATETIME.time()
            )
        };

        insert sessions;
    }

    @IsTest
    static void getExperienceSessionsForDate_works() {
        Experience__c experience = [
            SELECT Id
            FROM Experience__c
            WHERE Name = 'xp1'
            LIMIT 1
        ];

        Test.startTest();

        List<Session__c> sessions =
            ExperienceController.getExperienceSessionsForDate(
                experience.Id,
                REFERENCE_DATETIME.getTime()
            );

        Test.stopTest();

        System.assertEquals(2, sessions.size());
        System.assert(
            sessions[0].Start_Time__c < sessions[1].Start_Time__c,
            'Sessions should be ordered by start time.'
        );
    }

    @IsTest
    static void getExperiences_works() {
        Test.startTest();

        ExperienceController.PagedResult result =
            ExperienceController.getExperiences(
                'Cultural Tours & Workshops',
                1
            );

        Test.stopTest();

        System.assertEquals(1, result.totalItemCount);
        System.assertEquals(1, result.records.size());
        System.assertEquals(9, result.pageSize);
        System.assertEquals(1, result.pageNumber);
    }
}