<script setup>
import {
    ref,
    onMounted,
    onBeforeUnmount,
    watch,
    nextTick
} from 'vue'

const props = defineProps({
    modelValue: {
        type: [String, Number, Array],
        default: ''
    },
    options: {
        type: Array,
        default: () => []
    },
    placeholder: {
        type: String,
        default: 'Select...'
    },
    dropdownParent: {
        type: String,
        default: ''
    },
    loading: {
        type: Boolean,
        default: false
    },
    error: {
        type: String,
        default: ''
    }
})

const emit = defineEmits(['update:modelValue'])

const selectRef = ref(null)
let $select = null

const syncValue = () => {
    if (!$select) return

    $select
        .val(props.modelValue ?? null)
        .trigger('change.select2')
}

const syncLoading = () => {
    if (!$select) return

    $select
        .prop('disabled', props.loading || !!props.error)
        .trigger('change.select2')
}

onMounted(async () => {
    await nextTick()

    if (!window.jQuery?.fn?.select2 || !selectRef.value) {
        if(config.public.appEnv != 'production') console.error('Select2 plugin belum tersedia.')
        return
    }

    const $ = window.jQuery
    $select = $(selectRef.value)

    const config = {
        theme: 'bootstrap-5',
        placeholder: props.placeholder,
        width: '100%',
        dropdownParent: props.dropdownParent
            ? $(props.dropdownParent)
            : $('body')
    }

    $select.select2(config)

    syncValue()
    syncLoading()

    $select.on('change.vue-select2', () => {
        emit('update:modelValue', $select.val() ?? '')
    })
})

// Sinkronisasi options
watch(
    () => props.options,
    async () => {
        await nextTick()
        syncValue()
    },
    { deep: true, flush: 'post' }
)

// Sinkronisasi modelValue
watch(
    () => props.modelValue,
    async () => {
        await nextTick()
        syncValue()
    },
    { flush: 'post' }
)

// Sinkronisasi loading
watch(
    () => props.loading,
    () => {
        syncLoading()
    }
)

// Sinkronisasi error
watch(
    () => props.error,
    () => {
        syncLoading()
    }
)

onBeforeUnmount(() => {
    if (!$select) return

    $select.off('.vue-select2')

    if ($select.hasClass('select2-hidden-accessible')) {
        $select.select2('destroy')
    }

    $select = null
})
</script>

<template>
    <div class="position-relative" :aria-busy="loading">
        <select ref="selectRef" class="form-select">
            <option value=""></option>

            <option v-for="opt in options" :key="opt.id" :value="opt.id">
                {{ opt.text }}
            </option>
        </select>

        <!-- Loading Indicator -->
        <div v-if="loading" class="position-absolute top-50 end-0 translate-middle-y me-4"
            style="z-index: 5; pointer-events: none;">
            <span class="spinner-border spinner-border-sm text-primary" role="status" aria-label="Loading"></span>
        </div>
    </div>
    <div v-if="error" class="text-danger small mt-1">
        <i class="uil uil-exclamation-circle me-1"></i> {{ error }}
    </div>
</template>
