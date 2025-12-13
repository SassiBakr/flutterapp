export const FileService = {
  upload: async (name: string) => {
    // Demo: store nowhere, just return a fake URL
    return { url: `https://files.sav.local/${name}` };
  },
};

