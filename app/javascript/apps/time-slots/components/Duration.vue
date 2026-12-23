<script>
export default {
  props: [
    'modelValue' // Nombre de secondes
  ],
  emits: ['update:modelValue'],
  data() {
    return {
      // selection représente le choix effectué dans la liste
      // soit '0' (durée non définie)
      // soit une valeur dans les presets ci-dessous
      // soit 'custom', qui fait apparaître un champ de saisie des minutes
      selection: '0',
      presetValues: [
        ['1800', '30mn'],
        ['3600', '1h'],
        ['5400', '1h30'],
        ['7200', '2h'],
        ['9000', '2h30'],
        ['10800', '3h'],
        ['12600', '3h30'],
        ['14400', '4h'],
        ['18000', '5h'],
        ['21600', '6h'],
        ['25200', '7h'],
        ['28800', '8h'],
      ],
      lastEmitted: null,
    };
  },
  created() {
    if (this.isInPresetValues(this.modelValue)) {
      this.selection = String(this.modelValue);
    } else {
      this.selection = 'custom';
    }
  },
  watch: {
    modelValue(newVal) {
      if (newVal === this.lastEmitted) return;
      this.selection = this.isInPresetValues(newVal) ? String(newVal) : 'custom';
    },
    selection(newVal) {
      if (newVal !== 'custom') {
        this.seconds = Number(newVal);
      }
    },
  },
  computed: {
    seconds: {
      get() {
        return this.modelValue;
      },
      set(newValue) {
        this.lastEmitted = newValue;
        this.$emit('update:modelValue', newValue);
      }
    },
    minutes: {
      get() {
        return this.seconds / 60;
      },
      set(newValue) {
        this.seconds = newValue * 60;
      }
    },
  },
  methods: {
    isInPresetValues(value) {
      value = String(value);
      if (value === '0') {
        return true;
      }
      return this.presetValues.some(p => p[0] === value);
    },
    isCustom() {
      return this.selection === 'custom';
    },
  },
};
</script>

<template>
  <div>
    <select class="form-select" v-model="selection">
      <option value="0">{{ $t('timeSlots.duration.label') }}</option>
      <option v-for="value in presetValues" :key="value[0]" :value="value[0]">
        {{ value[1] }}
      </option>
      <option value="custom">{{ $t('timeSlots.duration.custom') }}</option>
    </select>
    <input
      v-if="isCustom()"
      v-model="minutes"
      type="number"
      class="form-control mt-2"
      min="0"
      />
  </div>
</template>
