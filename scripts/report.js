exports.summary = (results) => `${results.filter((r) => r.ok).length}/${results.length} passed`
