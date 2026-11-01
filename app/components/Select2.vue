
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

onMounted(async () => {
    await nextTick()

    if (!window.jQuery?.fn?.select2 || !selectRef.value) {
        console.error('Select2 plugin belum tersedia.')
        return
    }

    const $ = window.jQuery
    $select = $(selectRef.value)

    const config = {
        theme: 'bootstrap-5',
        placeholder: props.placeholder,
        width: '100%'
    }

    if (props.dropdownParent) {
        const parent = $(props.dropdownParent)

        if (parent.length) {
            config.dropdownParent = parent
        }
    }

    $select.select2(config)

    syncValue()

    $select.on('change.vue-select2', () => {
        emit('update:modelValue', $select.val() ?? '')
    })
})

// Vue tetap menjadi pemilik DOM option
watch(
    () => props.options,
    async () => {
        await nextTick()
        syncValue()
    },
    { deep: true, flush: 'post' }
)

watch(
    () => props.modelValue,
    async () => {
        await nextTick()
        syncValue()
    },
    { flush: 'post' }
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
    <select ref="selectRef" class="form-select">
        <option value=""></option>

        <option
            v-for="opt in options"
            :key="opt.id"
            :value="opt.id"
        >
            {{ opt.text }}
        </option>
    </select>
</template>
