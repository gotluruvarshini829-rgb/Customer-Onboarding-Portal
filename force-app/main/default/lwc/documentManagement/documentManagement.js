import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getPendingDocuments from '@salesforce/apex/OnboardingDocumentController.getPendingDocuments';
import updateVerification from '@salesforce/apex/DocumentVerificationController.updateVerification';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const COLUMNS = [
    { label: 'Document Name', fieldName: 'Name', type: 'text' },
    { label: 'File Name', fieldName: 'File_Name__c', type: 'text' },
    { label: 'Verification Status', fieldName: 'Verification_Status__c', type: 'text' }
];

export default class DocumentManagement extends LightningElement {
    columns = COLUMNS;
    documents = [];
    selectedDocumentId;
    decision = '';
    comments = '';
    error;
    isLoading = true;
    wiredDocumentsResult;

    decisionOptions = [
        { label: 'Verified', value: 'Verified' },
        { label: 'Rejected', value: 'Rejected' }
    ];

    @wire(getPendingDocuments)
    wiredDocuments(result) {
        this.wiredDocumentsResult = result;

        if (result.data) {
            this.documents = result.data;
            this.error = undefined;
            this.isLoading = false;
        } else if (result.error) {
            this.documents = [];
            this.error = result.error;
            this.isLoading = false;
        }
    }

    handleRowSelection(event) {
        const selectedRows = event.detail.selectedRows;
        this.selectedDocumentId =
            selectedRows.length > 0 ? selectedRows[0].Id : undefined;
    }

    handleDecisionChange(event) {
        this.decision = event.detail.value;
    }

    handleCommentsChange(event) {
        this.comments = event.target.value;
    }

    get isSubmitDisabled() {
        return !this.selectedDocumentId || !this.decision;
    }

    get hasDocuments() {
        return this.documents.length > 0;
    }

    get errorMessage() {
        if (this.error && this.error.body && this.error.body.message) {
            return this.error.body.message;
        }
        return 'Unable to load pending documents.';
    }

    async handleSubmit() {
        if (!this.selectedDocumentId || !this.decision) {
            return;
        }

        this.isLoading = true;

        try {
            await updateVerification({
                documentId: this.selectedDocumentId,
                decision: this.decision,
                comments: this.comments
            });

            this.showToast(
                'Success',
                'Document ' + this.decision.toLowerCase() + ' successfully.',
                'success'
            );

            this.selectedDocumentId = undefined;
            this.decision = '';
            this.comments = '';

            await refreshApex(this.wiredDocumentsResult);

        } catch (error) {
            this.showToast(
                'Error',
                error.body && error.body.message
                    ? error.body.message
                    : 'Document verification failed.',
                'error'
            );
        } finally {
            this.isLoading = false;
        }
    }

    async handleRefresh() {
        this.isLoading = true;

        try {
            await refreshApex(this.wiredDocumentsResult);
        } catch (error) {
            this.error = error;
        } finally {
            this.isLoading = false;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }
}