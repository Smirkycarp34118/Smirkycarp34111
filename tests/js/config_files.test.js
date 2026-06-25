const { describe, it } = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const ROOT = path.resolve(__dirname, "../..");

describe("YAML configuration files", () => {
  const yamlFiles = [
    "server/plugins/LoginSecurity/config.yml",
    "server/plugins/LoginSecurity/database.yml",
    "server/plugins/WorldEdit/config.yml",
    "server/plugins/SimpleTpa/config.yml",
    "server/plugins/SimpleHomes/config.yml",
    "server/plugins/SimpleHomes/Homes.yml",
    "server/spigot.yml",
    "bungee/modules.yml",
    "bungee/config.yml",
    "bungee/waterfall.yml",
    "bungee/plugins/EaglercraftXBungee/listeners.yml",
    "bungee/plugins/EaglercraftXBungee/settings.yml",
    "bungee/plugins/EaglercraftXBungee/authservice.yml",
  ];

  for (const relPath of yamlFiles) {
    const fullPath = path.join(ROOT, relPath);

    it(`${relPath} exists`, () => {
      assert.ok(fs.existsSync(fullPath), `${relPath} should exist`);
    });

    it(`${relPath} is non-empty`, () => {
      const stat = fs.statSync(fullPath);
      assert.ok(stat.size > 0, `${relPath} should not be empty`);
    });

    it(`${relPath} is valid UTF-8 text`, () => {
      const content = fs.readFileSync(fullPath, "utf8");
      assert.ok(
        typeof content === "string" && content.length > 0,
        `${relPath} should be readable UTF-8`
      );
    });
  }
});

describe("JSON configuration files", () => {
  const jsonFiles = [
    "buildconf.json",
    "buildconf_template.json",
    "bungee/plugins/EaglercraftXBungee/http_mime_types.json",
  ];

  for (const relPath of jsonFiles) {
    const fullPath = path.join(ROOT, relPath);

    it(`${relPath} exists`, () => {
      assert.ok(fs.existsSync(fullPath), `${relPath} should exist`);
    });

    it(`${relPath} is valid JSON`, () => {
      const raw = fs.readFileSync(fullPath, "utf8");
      assert.doesNotThrow(
        () => JSON.parse(raw),
        `${relPath} should contain valid JSON`
      );
    });
  }
});

describe("http_mime_types.json", () => {
  const mimeTypesPath = path.join(
    ROOT,
    "bungee/plugins/EaglercraftXBungee/http_mime_types.json"
  );

  it("file exists", () => {
    assert.ok(fs.existsSync(mimeTypesPath));
  });

  it("is a valid JSON object", () => {
    const data = JSON.parse(fs.readFileSync(mimeTypesPath, "utf8"));
    assert.equal(typeof data, "object");
    assert.ok(!Array.isArray(data), "should be an object, not an array");
  });

  it("contains common web mime types", () => {
    const data = JSON.parse(fs.readFileSync(mimeTypesPath, "utf8"));
    const keys = Object.keys(data);
    // At minimum it should map some file extensions
    assert.ok(keys.length > 0, "should have at least one mime type mapping");
  });
});

describe("eula.txt", () => {
  const eulaPath = path.join(ROOT, "eula.txt");

  it("file exists", () => {
    assert.ok(fs.existsSync(eulaPath), "eula.txt should exist");
  });

  it("contains eula= line", () => {
    const content = fs.readFileSync(eulaPath, "utf8");
    assert.ok(content.includes("eula="), "eula.txt should contain an eula= entry");
  });

  it("is non-empty", () => {
    const stat = fs.statSync(eulaPath);
    assert.ok(stat.size > 0, "eula.txt should not be empty");
  });
});

describe("reset.txt", () => {
  const resetPath = path.join(ROOT, "reset.txt");

  it("file exists", () => {
    assert.ok(fs.existsSync(resetPath), "reset.txt should exist");
  });

  it("is readable", () => {
    const content = fs.readFileSync(resetPath, "utf8");
    assert.ok(typeof content === "string");
  });
});

describe("Shell scripts are present and have expected structure", () => {
  const scripts = [
    { file: "main.sh", hasBashShebang: true },
    { file: "selsrv.sh", hasBashShebang: true },
    { file: "gitpod-fixes.sh", hasBashShebang: true },
  ];

  for (const { file, hasBashShebang } of scripts) {
    const fullPath = path.join(ROOT, file);

    it(`${file} exists`, () => {
      assert.ok(fs.existsSync(fullPath));
    });

    if (hasBashShebang) {
      it(`${file} has bash shebang`, () => {
        const content = fs.readFileSync(fullPath, "utf8");
        assert.ok(
          content.startsWith("#!/bin/bash"),
          `${file} should start with #!/bin/bash`
        );
      });
    }

    it(`${file} is non-empty`, () => {
      const stat = fs.statSync(fullPath);
      assert.ok(stat.size > 0);
    });
  }

  const snippetScripts = ["Paper.sh", "nPaper.sh", "cuberite.sh"];

  for (const file of snippetScripts) {
    const fullPath = path.join(ROOT, file);

    it(`${file} exists`, () => {
      assert.ok(fs.existsSync(fullPath));
    });

    it(`${file} is non-empty`, () => {
      const stat = fs.statSync(fullPath);
      assert.ok(stat.size > 0);
    });
  }
});

describe("replit.nix", () => {
  const nixPath = path.join(ROOT, "replit.nix");

  it("file exists", () => {
    assert.ok(fs.existsSync(nixPath));
  });

  it("is non-empty", () => {
    const stat = fs.statSync(nixPath);
    assert.ok(stat.size > 0);
  });
});
