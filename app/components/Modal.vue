<!-- components/Modal.vue -->
<script setup>
defineProps({
    modalId: {
        type: String,
        default: 'standard-modal'
    },
    modalTitle: {
        type: String,
        default: 'Informasi'
    },
    formId: {
        type: String,
        default: 'modal-form'
    },
    isLoading: {
        type: Boolean,
        default: false
    },
    // Tambahkan prop opsional untuk mengontrol mount state jika diperlukan
    show: {
        type: Boolean,
        default: true
    },
    modalSize: {
        type: String,
        default: ''
    },
    saveButton: {
        type: Boolean,
        default: true,
    }
})

defineEmits(['submit'])
</script>

<template>
    <div :id="modalId" class="modal fade" :class="modalSize" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h4 class="modal-title">{{ modalTitle }}</h4>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body p-0">
                    <slot />
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-light" data-bs-dismiss="modal">Close</button>
                    <button type="submit" v-if="saveButton" :form="formId" class="btn btn-primary" :disabled="isLoading">
                        <span v-if="isLoading" class="spinner-border spinner-border-sm me-1" role="status" aria-hidden="true"></span>
                        {{ isLoading ? 'Loading...' : 'Simpan' }}
                    </button>
                </div>
            </div>
        </div>
    </div>
</template>