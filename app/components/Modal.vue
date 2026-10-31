<!-- components/MyModal.vue -->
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
})

// Emit event jika tombol simpan di footer diklik
defineEmits(['submit'])
</script>

<template>
    <!-- Modal -->
    <div :id="modalId" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h4 class="modal-title">{{ modalTitle }}</h4>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <!-- Slot untuk konten dinamis di dalam modal -->
                    <slot />
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-light" data-bs-dismiss="modal">Tutup</button>
                    <!-- Tombol submit yang terhubung ke form menggunakan atribut form="" -->
                    <button type="submit" :form="formId" class="btn btn-primary" :disabled="isLoading">
                        <span v-if="isLoading" class="spinner-border spinner-border-sm me-1" role="status" aria-hidden="true"></span>
                        {{ isLoading ? 'Loading...' : 'Simpan' }}
                    </button>
                </div>
            </div><!-- /.modal-content -->
        </div><!-- /.modal-dialog -->
    </div><!-- /.modal -->
</template>