<!-- components/Select2.vue -->
<script setup>
import { ref, onMounted, onUnmounted, watch } from 'vue'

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
        default: '',
    }
})

const emit = defineEmits(['update:modelValue'])
const selectRef = ref(null)
let $select = null

onMounted(() => {
    // Pastikan berjalan di client-side dan jQuery + Select2 sudah ada
    if (typeof window !== 'undefined' && window.jQuery && window.jQuery.fn.select2) {
        const $ = window.jQuery
        $select = $(selectRef.value)

        // Inisialisasi Select2
        $select.select2({
            theme: 'bootstrap-5',
            placeholder: props.placeholder,
            width: '100%',
            dropdownParent: $(props.dropdownParent),
        })

        // Set nilai awal jika ada (misal saat mode edit)
        if (props.modelValue) {
            $select.val(props.modelValue).trigger('change')
        }

        // Tangkap event perubahan dari Select2 ke v-model Vue
        $select.on('change', function () {
            emit('update:modelValue', $(this).val())
        })
    } else {
        console.warn('jQuery atau Select2 belum ter-load di window!')
    }
})

// Pantau jika data options dari API berubah
watch(() => props.options, (newOptions) => {
    if ($select && window.jQuery) {
        const $ = window.jQuery
        // Kosongkan dan render ulang opsi
        $select.empty()
        
        // Tambahkan opsi placeholder kosong
        $select.append(new Option('', '', true, true))

        newOptions.forEach(item => {
            const newOption = new Option(item.text, item.id, false, false)
            $select.append(newOption)
        })

        $select.trigger('change')
        
        // Sinkronkan kembali nilai v-model jika ada
        if (props.modelValue) {
            $select.val(props.modelValue).trigger('change')
        }
    }
}, { deep: true })

// Pantau jika modelValue berubah dari luar
watch(() => props.modelValue, (newValue) => {
    if ($select && $select.val() !== newValue) {
        $select.val(newValue).trigger('change')
    }
})

onUnmounted(() => {
    if ($select && $select.data('select2')) {
        $select.select2('destroy')
    }
})
</script>

<template>
    <select ref="selectRef" class="form-select">
        <option></option>
        <option v-for="opt in options" :key="opt.id" :value="opt.id">
            {{ opt.text }}
        </option>
    </select>
</template>