export const useCurrencyFormat = (initialValue = '') => {
    const currencyRawValue = ref('')
    const currencyDisplayValue = ref('')

    const currencyFormat = (amount, currency = 'IDR', locale = 'id-ID') => {
        if (amount === null || amount === undefined || amount === '') {
            amount = 0;
        }

        const value = Number(amount)

        if (!Number.isFinite(value)) return '-'

        return new Intl.NumberFormat(locale, {
            style: 'currency',
            currency: currency,
            minimumFractionDigits: 0,
            maximumFractionDigits: 0,
        }).format(value)
    }

    const currencyHandleInput = (event) => {
        const input = event.target;
        const cursorPosition = input.selectionStart;
        const oldLength = input.value.length;

        const raw = input.value.replace(/\D/g, '');

        currencyRawValue.value = raw;
        currencyDisplayValue.value = currencyFormat(raw);

        input.value = currencyDisplayValue.value;

        const newLength = input.value.length;
        const newPosition = Math.max(0, cursorPosition + (newLength - oldLength))

        input.setSelectionRange(newPosition, newPosition);
    }

    const currencySetValue = (value) => {
        currencyRawValue.value = String(value ?? '').replace(/\D/g, '');
        currencyDisplayValue.value = currencyFormat(currencyRawValue.value);
    }

    currencySetValue(initialValue);

    return {
        currencyFormat,
        currencyRawValue,
        currencyDisplayValue,
        currencyHandleInput,
        currencySetValue,
    }
}