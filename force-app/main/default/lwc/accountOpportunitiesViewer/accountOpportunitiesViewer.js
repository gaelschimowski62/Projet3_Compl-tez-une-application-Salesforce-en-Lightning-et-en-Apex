import { LightningElement, api, wire } from 'lwc';

import getOpportunities
    from '@salesforce/apex/AccountOpportunitiesController.getOpportunities';

import { refreshApex } from '@salesforce/apex';

export default class AccountOpportunitiesViewer extends LightningElement {

    @api recordId;

    opportunities = [];
    error;
    wiredOpportunitiesResult;

    get hasNoOpportunities() {
    return this.opportunities.length === 0 && !this.error;
    }

    //permet de créér un compteur lors du rafraichissement
    showSuccessMessage = false;
    refreshTimeout;

    columns = [
        { label: 'Nom Opportunité', 
            fieldName: 'Name', 
            type: 'text',
            // centrage du texte et mise en couleur du texte 
            cellAttributes: {
            alignment: 'center',
            class: 'slds-text-color_success'
        }},
        { label: 'Montant', fieldName: 'Amount', type: 'currency', cellAttributes: {alignment: 'center',class: 'slds-text-color_weak'}},
        { label: 'Date de Clôture', fieldName: 'CloseDate', type: 'date', cellAttributes: {alignment: 'center',class: 'slds-text-color_weak'} },
        { label: 'Phase', fieldName: 'StageName', type: 'text', cellAttributes: {alignment: 'center',class: 'slds-text-color_weak'} }
    ];

    // Récupération des opportunités
    @wire(getOpportunities, { accountId: '$recordId' })
    wiredOpportunities(result) {

        this.wiredOpportunitiesResult = result;

        const { data, error } = result;

        //console.log('ID DU COMPTE : ', this.recordId);

    

        if (data) {

            this.opportunities = data;
            this.error = undefined;

            console.log('OPPORTUNITÉS RÉCUPÉRÉES : ', JSON.stringify(data));
            console.log('NOMBRE : ', data.length);

        } else if (error) {

            this.opportunities = [];
            this.error = error;

            console.error('ERREUR APEX : ', JSON.stringify(error));

        }
    }

    // Rafraîchissement du tableau V1
    /*async handleRafraichir() {

        try {

            await refreshApex(this.wiredOpportunitiesResult);

            console.log('Actualisation terminée');

        } catch (error) {

            this.error = error;
            console.error('ERREUR RAFRAÎCHISSEMENT : ', error);

        }
    }*/

        // Rafraîchissement du tableau V2 abvec un message apparaissant 10sec pour indiquer que les données ont bien été rafraichies.

        async handleRafraichir() {

    try {

        await refreshApex(this.wiredOpportunitiesResult);

        // Afficher le message de confirmation
        this.showSuccessMessage = true;

        // Annuler un ancien compteur si nécessaire
        clearTimeout(this.refreshTimeout);

        // Masquer le message après 5 secondes
        this.refreshTimeout = setTimeout(() => {
            this.showSuccessMessage = false;
        }, 5000);

        console.log('Actualisation terminée');

    } catch (error) {

        this.error = error;
        console.error('ERREUR RAFRAÎCHISSEMENT : ', error);

    }
}

disconnectedCallback() {
    clearTimeout(this.refreshTimeout);
}
}