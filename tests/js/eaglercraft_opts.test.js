const { describe, it } = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const OPTS_PATH = path.resolve(__dirname, "../../web/eaglercraft_opts.js");

describe("eaglercraft_opts.js", () => {
  it("file exists", () => {
    assert.ok(fs.existsSync(OPTS_PATH), "eaglercraft_opts.js should exist");
  });

  it("defines window.eaglercraftXOpts as a function", () => {
    const src = fs.readFileSync(OPTS_PATH, "utf8");
    assert.ok(
      src.includes("window.eaglercraftXOpts"),
      "should define window.eaglercraftXOpts"
    );
    assert.ok(
      /window\.eaglercraftXOpts\s*=\s*\(\)\s*=>/.test(src),
      "should be an arrow function returning config"
    );
  });

  it("returns an object with a lang property set to en_US", () => {
    const window = {};
    const src = fs.readFileSync(OPTS_PATH, "utf8");

    // Provide a mock window.location for the ws address computation
    Object.defineProperty(window, "location", {
      value: { href: "https://example.com:8081/" },
    });

    const fn = new Function("window", src + "\nreturn window.eaglercraftXOpts;");
    const opts = fn(window);
    const result = opts();

    assert.equal(result.lang, "en_US");
  });

  it("returns an object with a servers array", () => {
    const window = {};
    const src = fs.readFileSync(OPTS_PATH, "utf8");

    Object.defineProperty(window, "location", {
      value: { href: "https://example.com:8081/" },
    });

    const fn = new Function("window", src + "\nreturn window.eaglercraftXOpts;");
    const result = fn(window)();

    assert.ok(Array.isArray(result.servers), "servers should be an array");
    assert.ok(result.servers.length > 0, "servers should not be empty");
  });

  it("server address uses ws protocol derived from page URL", () => {
    const window = {};
    const src = fs.readFileSync(OPTS_PATH, "utf8");

    Object.defineProperty(window, "location", {
      value: { href: "https://myserver.com:8081/path" },
    });

    const fn = new Function("window", src + "\nreturn window.eaglercraftXOpts;");
    const result = fn(window)();

    const addr = result.servers[0].addr;
    assert.ok(addr.startsWith("ws"), "address should start with ws");
    // "https://myserver.com:8081/path".slice(4) = "s://myserver.com:8081/path"
    // "ws" + "s://myserver.com:8081/path" = "wss://myserver.com:8081/path"
    assert.equal(addr, "wss://myserver.com:8081/path");
  });

  it("server address converts http to ws correctly", () => {
    const window = {};
    const src = fs.readFileSync(OPTS_PATH, "utf8");

    Object.defineProperty(window, "location", {
      value: { href: "http://localhost:8081/" },
    });

    const fn = new Function("window", src + "\nreturn window.eaglercraftXOpts;");
    const result = fn(window)();

    const addr = result.servers[0].addr;
    // "http://localhost:8081/".slice(4) = "://localhost:8081/"
    // "ws" + "://localhost:8081/" = "ws://localhost:8081/"
    assert.equal(addr, "ws://localhost:8081/");
  });

  it("server entry has a name property", () => {
    const window = {};
    const src = fs.readFileSync(OPTS_PATH, "utf8");

    Object.defineProperty(window, "location", {
      value: { href: "https://example.com:8081/" },
    });

    const fn = new Function("window", src + "\nreturn window.eaglercraftXOpts;");
    const result = fn(window)();

    assert.equal(result.servers[0].name, "EaglercraftX Server");
  });
});
