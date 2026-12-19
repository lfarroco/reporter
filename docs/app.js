import { choose, start } from "./game.js";

const randomSeed = () => (Date.now() % 9973) | 0;

const el = (tag, className, text) => {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
};

const clearChildren = node => {
  while (node.firstChild) node.removeChild(node.firstChild);
};

const formatOneDecimal = value => (Math.round(value * 10) / 10).toFixed(1);

const stripSpeechEmoji = text =>
  text.replace(/^💬\s*/, "").replace(/💡\s*/g, "");

const isSeparatorRow = line =>
  /^\|[\s\-|]+\|$/.test(line.trim());

const isTableRow = line =>
  /^\|.*\|$/.test(line.trim());

const splitCells = line =>
  line
    .trim()
    .slice(1, -1)
    .split("|")
    .map(cell => cell.trim());

const mergeWrappedRows = rawRows =>
  rawRows.reduce((acc, cells) => {
    const isContinuation =
      acc.length > 0 &&
      ((cells[0] === "" && cells[1] === "") || (cells[1] === "" && (cells.length < 3 || cells[2] === "")));
    if (isContinuation) {
      const prev = acc[acc.length - 1];
      const merged = prev.map((value, idx) =>
        cells[idx] ? `${value} ${cells[idx]}`.trim() : value
      );
      return [...acc.slice(0, -1), merged];
    }
    return [...acc, cells];
  }, []);

const buildHtmlTable = (headers, rows) => {
  const table = el("table", "news-table");
  const thead = el("thead");
  const headRow = el("tr");
  headers.forEach(h => headRow.appendChild(el("th", "", h)));
  thead.appendChild(headRow);
  table.appendChild(thead);

  const tbody = el("tbody");
  rows.forEach(cells => {
    const tr = el("tr");
    cells.forEach(cell => tr.appendChild(el("td", "", cell)));
    tbody.appendChild(tr);
  });
  table.appendChild(tbody);
  return table;
};

const renderFormattedReply = (text, container) => {
  const lines = text.split("\n");
  let idx = 0;

  while (idx < lines.length) {
    const line = lines[idx];
    if (isTableRow(line) && idx + 1 < lines.length && isSeparatorRow(lines[idx + 1])) {
      const headers = splitCells(line);
      idx += 2;
      const bodyRows = [];
      while (idx < lines.length && isTableRow(lines[idx])) {
        bodyRows.push(splitCells(lines[idx]));
        idx += 1;
      }
      container.appendChild(buildHtmlTable(headers, mergeWrappedRows(bodyRows)));
      continue;
    }

    if (line.trim() !== "") {
      if (line.startsWith("💡")) {
        container.appendChild(el("div", "dispatch-lead", line.replace(/^💡\s*/, "")));
      } else if (line.includes("TRUE!") || line.includes("All stories resolved")) {
        container.appendChild(el("p", "dispatch-line dispatch-good", line));
      } else if (line.includes("FALSE!") || line.includes("risky to publish") || line.includes("not have enough")) {
        container.appendChild(el("p", "dispatch-line dispatch-warn", line));
      } else {
        container.appendChild(el("p", "dispatch-line", stripSpeechEmoji(line)));
      }
    }
    idx += 1;
  }
};

const renderCredibilityBar = credibility => {
  const bar = document.getElementById("stat-cred-bar");
  clearChildren(bar);
  const filled = Math.max(0, Math.min(10, Math.round(credibility * 10)));
  for (let i = 0; i < 10; i += 1) {
    bar.appendChild(el("span", i < filled ? "cred-pip filled" : "cred-pip"));
  }
};

const renderInsight = (insight, maxInsight) => {
  const target = document.getElementById("stat-insight");
  clearChildren(target);
  const wrap = el("span", "insight-pips");
  for (let i = 0; i < maxInsight; i += 1) {
    wrap.appendChild(el("span", i < insight ? "insight-dot filled" : "insight-dot"));
  }
  wrap.appendChild(el("span", "", `${insight}/${maxInsight}`));
  target.appendChild(wrap);
};

const renderStoryDesk = (view, onToggleLead) => {
  const desk = el("section", "story-desk");
  const head = el("div", "story-desk-head");
  head.appendChild(el("h2", "story-desk-title", view.storyDraftName || "Story Desk"));
  if (view.storyDraftName) {
    head.appendChild(el("span", "story-desk-meta", `${view.storyProgress} · ${view.storyPreview}`));
  }
  desk.appendChild(head);

  if (!view.storyDraftName) {
    desk.appendChild(el("p", "scene-body", view.body));
    return desk;
  }

  const whBar = el("div", "wh-bar");
  view.storyDimensions.forEach(dim => {
    const label = `${dim.covered ? "✓" : "○"} ${dim.name}`;
    whBar.appendChild(el("span", dim.covered ? "wh-pill covered" : "wh-pill", label));
  });
  desk.appendChild(whBar);

  if (view.storyLeads.length > 0) {
    const table = el("table", "news-table interactive-table");
    const thead = el("thead");
    const hr = el("tr");
    ["Use", "Lead", "Source", "Covers"].forEach(title => hr.appendChild(el("th", "", title)));
    thead.appendChild(hr);
    table.appendChild(thead);

    const tbody = el("tbody");
    view.storyLeads.forEach(lead => {
      const tr = el("tr", lead.selected ? "selected-row clickable-row" : "clickable-row");
      tr.appendChild(el("td", "check-cell", lead.selected ? "☑" : "☐"));
      tr.appendChild(el("td", "", lead.description));
      tr.appendChild(el("td", "", lead.source));
      tr.appendChild(el("td", "", lead.covers));
      tr.addEventListener("click", () => onToggleLead(lead.optionIndex));
      tbody.appendChild(tr);
    });
    table.appendChild(tbody);
    desk.appendChild(table);
  } else {
    desk.appendChild(el("p", "scene-body", "No leads discovered for this story yet. Head into town to investigate."));
  }

  if (view.undiscoveredLeadCount > 0) {
    const plural = view.undiscoveredLeadCount === 1 ? "lead remains" : "leads remain";
    desk.appendChild(
      el("p", "undiscovered-note", `${view.undiscoveredLeadCount} undiscovered ${plural} out in town.`)
    );
  }

  return desk;
};

const createApp = () => {
  let session = start(randomSeed());
  let selectedPos = 0;

  const stageEl = document.getElementById("stage");
  const choicesEl = document.getElementById("choices");
  const choicesPanelEl = document.getElementById("choices-panel");
  const hintEl = document.getElementById("controls-hint");

  const restart = () => {
    session = start(randomSeed());
    selectedPos = 0;
    render();
  };

  const pickOptionIndex = optionIndex => {
    if (session.view.victory || session.view.gameOver) return;
    session = choose(session.state)(optionIndex);
    selectedPos = 0;
    render();
    window.scrollTo({ top: 0, behavior: "smooth" });
  };

  const pickPosition = pos => {
    const opt = session.view.options[pos];
    if (!opt) return;
    pickOptionIndex(opt.index);
  };

  const updateActiveHighlight = () => {
    const buttons = choicesEl.querySelectorAll(".choice-btn");
    buttons.forEach((btn, idx) => {
      btn.classList.toggle("active", idx === selectedPos);
    });
  };

  const renderChoices = options => {
    clearChildren(choicesEl);
    options.forEach((opt, pos) => {
      const cls = pos === selectedPos ? "choice-btn active" : "choice-btn";
      const btn = el("button", cls);
      btn.type = "button";
      btn.appendChild(el("span", "choice-num", `${pos + 1}.`));
      btn.appendChild(el("span", "choice-label", opt.label));
      btn.addEventListener("click", () => pickOptionIndex(opt.index));
      btn.addEventListener("mouseenter", () => {
        selectedPos = pos;
        updateActiveHighlight();
      });
      choicesEl.appendChild(btn);
    });
  };

  const render = () => {
    const { view } = session;

    document.body.classList.toggle("night", view.timeOfDay === "Night");
    const clockEl = document.getElementById("meta-clock");
    clockEl.textContent = `${view.clock} · ${view.timeOfDay.toUpperCase()}`;
    clockEl.classList.toggle("night-badge", view.timeOfDay === "Night");
    document.getElementById("stat-location").textContent = view.locationName;
    document.getElementById("stat-cred-num").textContent = formatOneDecimal(view.credibility);
    renderCredibilityBar(view.credibility);
    renderInsight(view.insight, view.maxInsight);
    document.getElementById("stat-stories").textContent = `${view.resolvedCount}/${view.totalStories}`;

    clearChildren(stageEl);

    if (view.mode === "victory" || view.mode === "gameover") {
      const card = el("section", `ending-card ${view.mode}`);
      card.appendChild(
        el("div", "ending-banner", view.victory ? "SPECIAL EDITION · VICTORY" : "FINAL NOTICE · GAME OVER")
      );
      card.appendChild(
        el("h2", "ending-title", view.victory ? "Front Page Breakthrough!" : "Press Pass Revoked")
      );
      if (view.lastReply) {
        const report = el("div", "dispatch-card");
        renderFormattedReply(view.lastReply, report);
        card.appendChild(report);
      }
      const btn = el("button", "primary-btn", "Start New Edition");
      btn.type = "button";
      btn.addEventListener("click", restart);
      card.appendChild(btn);
      stageEl.appendChild(card);

      choicesPanelEl.classList.add("hidden");
      hintEl.textContent = "Press Enter or click Start New Edition to play again";
      return;
    }

    choicesPanelEl.classList.remove("hidden");
    hintEl.textContent = "Click an option, press 1–9, or use ↑/↓ (W/S) + Enter";

    if (view.mode === "dialogue") {
      const card = el("section", "dialogue-card");
      card.appendChild(el("div", "dialogue-speaker", `Interview — ${view.speakerName}`));
      const parts = view.lastReply.split("\n");
      const speechLines = parts.filter(line => !line.startsWith("💡"));
      const leadLines = parts.filter(line => line.startsWith("💡"));
      if (speechLines.length > 0) {
        card.appendChild(el("p", "dialogue-quote", stripSpeechEmoji(speechLines.join(" "))));
      }
      leadLines.forEach(line => {
        card.appendChild(el("div", "dispatch-lead", line.replace(/^💡\s*/, "")));
      });
      stageEl.appendChild(card);
    } else if (view.mode === "story-builder") {
      stageEl.appendChild(renderStoryDesk(view, pickOptionIndex));
      if (view.lastReply) {
        const dispatch = el("section", "dispatch-card");
        renderFormattedReply(view.lastReply, dispatch);
        stageEl.appendChild(dispatch);
      }
    } else {
      const scene = el("section", "scene-card");
      const kicker = view.mode === "notebook" ? "REPORTER'S NOTEBOOK" : view.timeOfDay.toUpperCase();
      scene.appendChild(el("div", "section-kicker", kicker));
      scene.appendChild(el("h2", "scene-headline", view.mode === "notebook" ? "Field Notes" : view.locationName));
      if (view.body) {
        scene.appendChild(el("p", "scene-body", view.body));
      }
      stageEl.appendChild(scene);

      if (view.lastReply) {
        const dispatch = el("section", "dispatch-card");
        renderFormattedReply(view.lastReply, dispatch);
        stageEl.appendChild(dispatch);
      } else if (view.mode === "explore") {
        stageEl.appendChild(
          el(
            "p",
            "opening-brief",
            "Two town mysteries are brewing. Check the Town Square notice board, interview locals, investigate leads, and file both stories from your typewriter."
          )
        );
      }
    }

    renderChoices(view.options);
  };

  document.getElementById("restart-btn").addEventListener("click", restart);

  window.addEventListener("keydown", event => {
    if (event.metaKey || event.ctrlKey || event.altKey) return;
    const { view } = session;

    if (view.victory || view.gameOver) {
      if (event.key === "Enter") {
        event.preventDefault();
        restart();
      }
      return;
    }

    const count = view.options.length;
    if (count === 0) return;

    const key = event.key.toLowerCase();
    if (key === "arrowdown" || key === "s") {
      event.preventDefault();
      selectedPos = selectedPos >= count - 1 ? 0 : selectedPos + 1;
      updateActiveHighlight();
    } else if (key === "arrowup" || key === "w") {
      event.preventDefault();
      selectedPos = selectedPos <= 0 ? count - 1 : selectedPos - 1;
      updateActiveHighlight();
    } else if (key === "enter") {
      event.preventDefault();
      pickPosition(selectedPos);
    } else if (key >= "1" && key <= "9") {
      const num = Number(key);
      if (num <= count) {
        event.preventDefault();
        pickPosition(num - 1);
      }
    }
  });

  render();
};

createApp();
