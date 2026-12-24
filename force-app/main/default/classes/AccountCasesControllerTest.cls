@IsTest
// C'est une annotation Apex.
// Une annotation est une indication que l'on donne à Salesforce pour lui expliquer comment utiliser une classe ou une méthode.
// Cette classe sert à effectuer des tests unitaires.

private class AccountCasesControllerTest {

// - private : la classe est privée et utilisée dans le contexte prévu par Salesforce pour les tests.
// - class : indique que nous créons une classe.
// - AccountCasesControllerTest : c'est le nom de notre classe.

    @TestSetup
    // Permet de créer des données de test utilisables par toutes les méthodes de test de la classe.

    static void setupTestData() {

        // @TestSetup : prépare les données de test.
        // static : la méthode appartient à la classe, pas à une instance.
        // void : la méthode ne retourne aucune valeur.
        // setupTestData() : nom de la méthode.
        // { } : délimite le contenu de la méthode.

        // Création de deux comptes
        Account account1 = new Account(
            Name = 'Compte Test 1'
        );

        Account account2 = new Account(
            Name = 'Compte Test 2'
        );

        insert new List<Account>{account1, account2};

        // Instruction DML (Data Manipulation Language).
        // Elle permet d'enregistrer des données dans Salesforce.
        // - List<Account> : une liste contenant des objets Account.
        // - {account1, account2} : les deux comptes que nous souhaitons ajouter.
        // - insert : enregistre cette liste dans Salesforce.

        // Création de plusieurs Cases pour le compte 1
        List<Case> casesList = new List<Case>();

        // La boucle FOR permet de créer automatiquement 7 Cases.
        // Integer i = 1 : le compteur commence à 1.
        // i <= 7 : la boucle continue tant que i est inférieur ou égal à 7.
        // i++ : ajoute 1 au compteur à chaque tour.

        for (Integer i = 1; i <= 7; i++) {

            casesList.add(new Case(
                AccountId = account1.Id,
                Subject = 'Problème technique ' + i,
                Status = 'New',
                Priority = 'High'
            ));
        }

        // Création d'un Case pour le compte 2
        casesList.add(new Case(
            AccountId = account2.Id,
            Subject = 'Problème technique autre compte',
            Status = 'New',
            Priority = 'Medium'
        ));

        // Enregistrement des 8 Cases dans Salesforce.
        insert casesList;

    }

    // Résultat de la préparation :
    // - 7 Cases associés au Compte Test 1.
    // - 1 Case associé au Compte Test 2.


    // =====================================================
    // TEST 1 : Vérifier la recherche par sujet
    // =====================================================

    @IsTest
    static void testFindCasesBySubject() {

        // Cette méthode vérifie que notre recherche fonctionne correctement.

        // Requête SOQL permettant de récupérer le compte
        // dont le nom est "Compte Test 1".
        // LIMIT 1 : récupère au maximum un compte.

        Account account = [
            SELECT Id
            FROM Account
            WHERE Name = 'Compte Test 1'
            LIMIT 1
        ];

        // Commence la partie du code que nous souhaitons tester.
        Test.startTest();

        // Appel de la méthode de notre classe :
        // AccountCasesController.findCasesBySubject()

        // 1. account.Id : identifiant du compte sur lequel effectuer la recherche.
        // 2. 'technique' : texte recherché dans le sujet.

        // Le résultat est stocké dans une liste de Cases.
        List<Case> results =
            AccountCasesController.findCasesBySubject(
                account.Id,
                'technique'
            );

        // Termine la partie du code testée.
        Test.stopTest();


        // ASSERTIONS :
        // Une assertion permet de vérifier qu'un résultat
        // correspond à ce que nous attendons.

        // System.assertEquals : compare deux valeurs.
        // Si elles sont différentes, le test échoue.

        System.assertEquals(
            5,
            results.size(),
            'La méthode doit retourner 5 résultats maximum.'
        );

        // System.assertEquals(VALEUR_ATTENDUE, VALEUR_OBTENUE, MESSAGE).
        // - 5 : nombre de résultats attendu.
        // - results.size() : nombre de résultats réellement obtenus.
        // - Le message explique pourquoi le test échoue.


        // Pour chaque Case présent dans results,
        // exécute les instructions suivantes.
        // c représente le Case actuellement parcouru.

        for (Case c : results) {

            // System.assert : vérifie qu'une condition est vraie.

            // contains() vérifie si le sujet contient le texte recherché.
            System.assert(
                c.Subject.contains('technique'),
                'Le sujet doit contenir le texte recherché.'
            );

            // Vérifie que le Case appartient bien au compte recherché.
            // account.Id : identifiant du compte recherché.
            // c.AccountId : identifiant du compte associé au Case.

            System.assertEquals(
                account.Id,
                c.AccountId,
                'Les Cases doivent appartenir au compte recherché.'
            );
        }
    }


    // =====================================================
    // TEST 2 : Vérifier qu'aucun résultat ne correspond
    // =====================================================

    @IsTest
    static void testNoCasesFound() {

        // Récupération du compte Compte Test 1.
        Account account = [
            SELECT Id
            FROM Account
            WHERE Name = 'Compte Test 1'
            LIMIT 1
        ];

        Test.startTest();

        // Recherche d'un sujet qui n'existe pas.
        List<Case> results =
            AccountCasesController.findCasesBySubject(
                account.Id,
                'SujetInexistant'
            );

        Test.stopTest();

        // Aucun Case ne contient ce texte dans son sujet.
        // La liste doit donc être vide.

        System.assertEquals(
            0,
            results.size(),
            'La liste doit être vide si aucun Case ne correspond.'
        );
    }


    // =====================================================
    // TEST 3 : Vérifier le filtrage par compte
    // =====================================================

    @IsTest
    static void testAccountFiltering() {

        // Récupération du deuxième compte.
        Account account = [
            SELECT Id
            FROM Account
            WHERE Name = 'Compte Test 2'
            LIMIT 1
        ];

        Test.startTest();

        // Recherche des Cases associés au deuxième compte.
        // Le sujet doit contenir le mot 'technique'.

        List<Case> results =
            AccountCasesController.findCasesBySubject(
                account.Id,
                'technique'
            );

        Test.stopTest();

        // Nous avons créé un seul Case pour le deuxième compte.
        // Nous attendons donc exactement un résultat.

        System.assertEquals(
            1,
            results.size(),
            'Seul le Case du deuxième compte doit être retourné.'
        );

        // Vérification que le Case retourné appartient bien
        // au compte recherché.

        // results[0] : récupère le premier Case de la liste.
        // AccountId : récupère l'identifiant du compte associé.

        System.assertEquals(
            account.Id,
            results[0].AccountId,
            'Le Case doit appartenir au Compte Test 2.'
        );
    }


    // =====================================================
    // TEST 4 : Vérifier que la méthode ne retourne pas
    // plus de 5 résultats
    // =====================================================

    @IsTest
    static void testLimitFiveCases() {

        // Récupération du premier compte.
        Account account = [
            SELECT Id
            FROM Account
            WHERE Name = 'Compte Test 1'
            LIMIT 1
        ];

        Test.startTest();

        // Recherche des Cases contenant le mot 'Problème'.
        // Les 7 Cases du premier compte correspondent à cette recherche.

        List<Case> results =
            AccountCasesController.findCasesBySubject(
                account.Id,
                'Problème'
            );

        Test.stopTest();

        // La requête SOQL de notre classe principale contient LIMIT 5.
        // Même si 7 Cases correspondent à la recherche,
        // la méthode doit en retourner uniquement 5.

        System.assertEquals(
            5,
            results.size(),
            'La méthode ne doit jamais retourner plus de 5 Cases.'
        );
    }

}