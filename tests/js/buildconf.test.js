const { describe, it } = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const ROOT = path.resolve(__dirname, "../..");
const CONF_PATH = path.join(ROOT, "buildconf.json");
const TEMPLATE_PATH = path.join(ROOT, "buildconf_template.json");

describe("buildconf.json", () => {
  it("file exists", () => {
    assert.ok(fs.existsSync(CONF_PATH), "buildconf.json should exist");
  });

  it("is valid JSON", () => {
    const raw = fs.readFileSync(CONF_PATH, "utf8");
    assert.doesNotThrow(() => JSON.parse(raw), "should be valid JSON");
  });

  it("contains all required fields", () => {
    const conf = JSON.parse(fs.readFileSync(CONF_PATH, "utf8"));
    const requiredFields = [
      "repositoryFolder",
      "modCoderPack",
      "minecraftJar",
      "assetsIndex",
      "outputDirectory",
      "temporaryDirectory",
      "ffmpeg",
      "productionIndex",
      "productionFavicon",
      "addScripts",
      "removeScripts",
      "injectInOffline",
      "mavenURL",
      "mavenLocal",
      "generateOfflineDownload",
      "offlineDownloadTemplate",
      "keepTemporaryFiles",
      "writeSourceMap",
      "minifying",
    ];

    for (const field of requiredFields) {
      assert.ok(field in conf, `buildconf.json should have field: ${field}`);
    }
  });

  it("addScripts includes eaglercraft_opts.js", () => {
    const conf = JSON.parse(fs.readFileSync(CONF_PATH, "utf8"));
    assert.ok(
      Array.isArray(conf.addScripts),
      "addScripts should be an array"
    );
    assert.ok(
      conf.addScripts.includes("eaglercraft_opts.js"),
      "addScripts should include eaglercraft_opts.js"
    );
  });

  it("mavenURL is a valid URL", () => {
    const conf = JSON.parse(fs.readFileSync(CONF_PATH, "utf8"));
    assert.doesNotThrow(
      () => new URL(conf.mavenURL),
      "mavenURL should be a valid URL"
    );
  });

  it("generateOfflineDownload is a boolean", () => {
    const conf = JSON.parse(fs.readFileSync(CONF_PATH, "utf8"));
    assert.equal(typeof conf.generateOfflineDownload, "boolean");
  });

  it("keepTemporaryFiles is a boolean", () => {
    const conf = JSON.parse(fs.readFileSync(CONF_PATH, "utf8"));
    assert.equal(typeof conf.keepTemporaryFiles, "boolean");
  });

  it("writeSourceMap is a boolean", () => {
    const conf = JSON.parse(fs.readFileSync(CONF_PATH, "utf8"));
    assert.equal(typeof conf.writeSourceMap, "boolean");
  });

  it("minifying is a boolean", () => {
    const conf = JSON.parse(fs.readFileSync(CONF_PATH, "utf8"));
    assert.equal(typeof conf.minifying, "boolean");
  });

  it("ffmpeg field is set", () => {
    const conf = JSON.parse(fs.readFileSync(CONF_PATH, "utf8"));
    assert.equal(typeof conf.ffmpeg, "string");
    assert.ok(conf.ffmpeg.length > 0, "ffmpeg should not be empty");
  });
});

describe("buildconf_template.json", () => {
  it("file exists", () => {
    assert.ok(
      fs.existsSync(TEMPLATE_PATH),
      "buildconf_template.json should exist"
    );
  });

  it("is valid JSON", () => {
    const raw = fs.readFileSync(TEMPLATE_PATH, "utf8");
    assert.doesNotThrow(() => JSON.parse(raw), "should be valid JSON");
  });

  it("contains BASEDIR placeholder", () => {
    const raw = fs.readFileSync(TEMPLATE_PATH, "utf8");
    assert.ok(raw.includes("BASEDIR"), "template should contain BASEDIR");
  });

  it("BASEDIR appears in repositoryFolder", () => {
    const conf = JSON.parse(fs.readFileSync(TEMPLATE_PATH, "utf8"));
    assert.ok(
      conf.repositoryFolder.includes("BASEDIR"),
      "repositoryFolder should contain BASEDIR"
    );
  });

  it("BASEDIR appears in productionIndex", () => {
    const conf = JSON.parse(fs.readFileSync(TEMPLATE_PATH, "utf8"));
    assert.ok(
      conf.productionIndex.includes("BASEDIR"),
      "productionIndex should contain BASEDIR"
    );
  });

  it("BASEDIR appears in productionFavicon", () => {
    const conf = JSON.parse(fs.readFileSync(TEMPLATE_PATH, "utf8"));
    assert.ok(
      conf.productionFavicon.includes("BASEDIR"),
      "productionFavicon should contain BASEDIR"
    );
  });

  it("BASEDIR appears in offlineDownloadTemplate", () => {
    const conf = JSON.parse(fs.readFileSync(TEMPLATE_PATH, "utf8"));
    assert.ok(
      conf.offlineDownloadTemplate.includes("BASEDIR"),
      "offlineDownloadTemplate should contain BASEDIR"
    );
  });

  it("template has same keys as buildconf.json", () => {
    const conf = JSON.parse(fs.readFileSync(CONF_PATH, "utf8"));
    const template = JSON.parse(fs.readFileSync(TEMPLATE_PATH, "utf8"));

    const confKeys = Object.keys(conf).sort();
    const templateKeys = Object.keys(template).sort();

    assert.deepEqual(
      templateKeys,
      confKeys,
      "template and buildconf should have the same keys"
    );
  });

  it("BASEDIR substitution produces valid paths", () => {
    const raw = fs.readFileSync(TEMPLATE_PATH, "utf8");
    const substituted = raw.replace(/BASEDIR/g, "/home/user/project");
    const conf = JSON.parse(substituted);

    assert.ok(
      conf.repositoryFolder.startsWith("/"),
      "repositoryFolder should be an absolute path after substitution"
    );
    assert.ok(
      !conf.repositoryFolder.includes("BASEDIR"),
      "BASEDIR should be fully replaced"
    );
  });

  it("non-BASEDIR fields match between template and buildconf", () => {
    const conf = JSON.parse(fs.readFileSync(CONF_PATH, "utf8"));
    const template = JSON.parse(fs.readFileSync(TEMPLATE_PATH, "utf8"));

    // Fields that don't use BASEDIR should be identical
    const staticFields = [
      "modCoderPack",
      "minecraftJar",
      "assetsIndex",
      "outputDirectory",
      "temporaryDirectory",
      "ffmpeg",
      "addScripts",
      "removeScripts",
      "injectInOffline",
      "mavenURL",
      "mavenLocal",
      "generateOfflineDownload",
      "keepTemporaryFiles",
      "writeSourceMap",
      "minifying",
    ];

    for (const field of staticFields) {
      assert.deepEqual(
        template[field],
        conf[field],
        `${field} should match between template and buildconf`
      );
    }
  });
});
