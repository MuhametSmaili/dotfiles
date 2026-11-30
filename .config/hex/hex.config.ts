import { defineHexConfig } from "@hex/commands";
import { spokenLayout } from "./spoken-layout.ts";

// Docs: https://anoma.ly/hex/docs/transforms
export default defineHexConfig({
  transformations: {
    "spoken-layout": {
      name: "Spoken line breaks",
      description: 'Say "new line", "new paragraph", or "new bullet"',
      transform: (text) => spokenLayout(text),
    },
  },
});
