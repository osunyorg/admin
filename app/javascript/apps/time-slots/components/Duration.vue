<script>
export default {
  props: [
    'modelValue'
  ],
  emits: ['update:modelValue'],
  data() {
    return {
      preset: '0', // sélection par défaut
      custom: 42*60, // 42 minutes (parce que Douglas Adams)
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
    };
  },
  created() {
    if (this.isInPresetValues(this.modelValue)) {
      this.preset = this.modelValue;
    } else {
      this.preset = 'custom';
      this.custom = this.modelValue;
    }
  },
  watch: {
    preset(newVal) {
      if (newVal === 'custom') {
        this.$emit('update:modelValue', this.custom);
      } else {
        this.$emit('update:modelValue', newVal);
      }
    },
    custom(newVal) {
      if (this.isCustom()) {
        this.$emit('update:modelValue', newVal);
      }
    },
    modelValue(newVal) {
      if (this.isCustom()) {
        this.custom = newVal;
      } else if (this.isInPresetValues(newVal)) {
        this.preset = String(newVal);
      }
    }
  },
  computed: {
    minutes: {
      get() {
        return this.custom / 60;
      },
      set(newValue) {
        // this.preset = 'custom';
        this.custom = newValue * 60;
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
      return this.preset === 'custom';
    },
  },
};
</script>

<template>
  <div>
    <select class="form-select" v-model="preset">
      <option value="0">{{ $t('timeSlots.duration.label') }}</option>
      <option v-for="value in presetValues" :key="value[0]" :value="value[0]">
        {{ value[1] }}
      </option>
      <option value="custom">{{ $t('timeSlots.duration.custom') }}</option>
    </select>
    <div v-if="isCustom()" class="mt-2">
      <input type="number" class="form-control" v-model="minutes">
    </div>
  </div>
</template>
