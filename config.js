const CONFIG = {
  get(key) {
    const value = PropertiesService
      .getScriptProperties()
      .getProperty(key);

    if (!value) {
      throw new Error(`Missing configuration: ${key}`);
    }

    return value;
  },

  get SHEET_ID() {
    return this.get('SHEET_ID');
  },

  get DOC_CV_ID() {
    return this.get('DOC_CV_ID');
  },

  get DRIVE_FOLDER_ID() {
    return this.get('DRIVE_FOLDER_ID');
  },

  get BASE_URL() {
    return this.get('BASE_URL');
  }
};