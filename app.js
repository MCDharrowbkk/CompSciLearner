const appState = {
  role: "teacher",
  assignments: [
    {
      title: "Algorithmic thinking: trace tables",
      type: "Quiz",
      due: "Thu 11 Jun",
      progress: 84,
      status: "11 awaiting review",
      tone: "amber",
    },
    {
      title: "Binary, denary, hexadecimal recap",
      type: "Reading",
      due: "Fri 12 Jun",
      progress: 72,
      status: "On track",
      tone: "green",
    },
    {
      title: "Python validation challenge",
      type: "Code task",
      due: "Mon 15 Jun",
      progress: 39,
      status: "6 not started",
      tone: "red",
    },
  ],
  units: [
    ["Data representation", 91],
    ["Algorithms and pseudocode", 74],
    ["Programming concepts", 68],
    ["Networks and cyber security", 53],
  ],
  students: [
    ["Anya R.", "8 min ago", 88, [1, 1, 1, 0, 1], "Secure"],
    ["Beam T.", "22 min ago", 72, [1, 1, 0, 0, 1], "Watch"],
    ["Daniel K.", "Yesterday", 94, [1, 1, 1, 1, 1], "Secure"],
    ["Mali S.", "2 days ago", 48, [1, 0, 0, 0, 0], "Support"],
    ["Theo W.", "3 days ago", 61, [1, 0, 1, 0, 0], "Watch"],
  ],
  library: [
    {
      title: "Programming Fundamentals",
      copy: "Sequencing, selection, iteration, validation, testing, and debugging.",
      tag: "12 lessons",
    },
    {
      title: "Computational Thinking",
      copy: "Decomposition, abstraction, pattern recognition, algorithms, and dry runs.",
      tag: "8 lessons",
    },
    {
      title: "Systems and Networks",
      copy: "Hardware, software, logic gates, networks, protocols, and cyber security.",
      tag: "15 lessons",
    },
  ],
};

const titleMap = {
  dashboard: {
    teacher: "Good afternoon, Mr Shah",
    student: "Good afternoon, Anya",
  },
  assignments: {
    teacher: "Assignments",
    student: "Your assignments",
  },
  insights: {
    teacher: "Class insights",
    student: "Your progress",
  },
  library: {
    teacher: "CS Library",
    student: "CS Library",
  },
};

const roleToggle = document.querySelector("#roleToggle");
const viewTitle = document.querySelector("#viewTitle");
const assignmentList = document.querySelector("#assignmentList");
const unitList = document.querySelector("#unitList");
const studentTable = document.querySelector("#studentTable");
const libraryGrid = document.querySelector("#libraryGrid");
const form = document.querySelector("#assignmentForm");
const preview = document.querySelector("#assignmentPreview");

function getActiveView() {
  return window.location.hash.replace("#", "") || "dashboard";
}

function setView(view) {
  document.querySelectorAll(".view").forEach((section) => {
    section.classList.toggle("active", section.id === view);
  });

  document.querySelectorAll("[data-view-link]").forEach((link) => {
    link.classList.toggle("active", link.dataset.viewLink === view);
  });

  viewTitle.textContent = titleMap[view]?.[appState.role] || "Harrow CS";
}

function renderAssignments() {
  assignmentList.innerHTML = appState.assignments
    .map(
      (assignment) => `
      <article class="assignment-card">
        <div>
          <span class="pill">${assignment.type}</span>
          <h3>${assignment.title}</h3>
          <p>Due ${assignment.due} · ${assignment.progress}% submitted</p>
          <div class="progress-line" aria-label="${assignment.progress}% submitted">
            <span style="width: ${assignment.progress}%"></span>
          </div>
        </div>
        <span class="pill ${assignment.tone}">${assignment.status}</span>
      </article>
    `,
    )
    .join("");
}

function renderUnits() {
  unitList.innerHTML = appState.units
    .map(
      ([unit, progress]) => `
      <div class="unit-row">
        <div class="unit-meta">
          <strong>${unit}</strong>
          <span>${progress}%</span>
        </div>
        <div class="progress-line" aria-label="${unit} ${progress}% complete">
          <span style="width: ${progress}%"></span>
        </div>
      </div>
    `,
    )
    .join("");
}

function renderStudents() {
  const rows = appState.students
    .map(([name, active, score, dots, status]) => {
      const tone = status === "Support" ? "red" : status === "Watch" ? "amber" : "green";
      return `
        <div class="student-row">
          <div class="avatar-name">
            <span class="avatar">${name[0]}</span>
            <strong>${name}</strong>
          </div>
          <span>${active}</span>
          <div class="activity-dots" aria-label="Recent assignment completion">
            ${dots.map((done) => `<span class="dot ${done ? "done" : ""}"></span>`).join("")}
          </div>
          <span class="pill ${tone}">${score}% · ${status}</span>
        </div>
      `;
    })
    .join("");

  studentTable.innerHTML = `
    <div class="student-head">
      <span>Student</span>
      <span>Last active</span>
      <span>Last five tasks</span>
      <span>Average</span>
    </div>
    ${rows}
  `;
}

function renderLibrary() {
  libraryGrid.innerHTML = appState.library
    .map(
      (item) => `
      <article class="library-card">
        <div class="module-art" aria-hidden="true"></div>
        <div class="library-card-content">
          <span class="pill">${item.tag}</span>
          <h3>${item.title}</h3>
          <p>${item.copy}</p>
          <button class="primary-button" type="button">Open Module</button>
        </div>
      </article>
    `,
    )
    .join("");
}

function renderPreview() {
  const data = new FormData(form);
  const title = data.get("title");
  const type = data.get("type");
  const due = new Date(`${data.get("due")}T00:00:00`).toLocaleDateString("en-GB", {
    weekday: "short",
    day: "numeric",
    month: "short",
  });
  const instructions = data.get("instructions");

  preview.innerHTML = `
    <span class="pill">${type}</span>
    <h3>${title}</h3>
    <p>${instructions}</p>
    <div class="task-stack">
      <div class="task-item"><strong>Recipients</strong><span>Year 10 Set 1 · 24 students</span></div>
      <div class="task-item"><strong>Deadline</strong><span>${due}</span></div>
      <div class="task-item"><strong>Tracking</strong><span>Completion, score, attempts, last activity</span></div>
    </div>
  `;
}

roleToggle.addEventListener("change", () => {
  appState.role = roleToggle.checked ? "student" : "teacher";
  document.body.dataset.role = appState.role;
  setView(getActiveView());
});

window.addEventListener("hashchange", () => setView(getActiveView()));

form.addEventListener("input", renderPreview);
form.addEventListener("submit", (event) => {
  event.preventDefault();
  renderPreview();
});

document.querySelector("#googleButton").addEventListener("click", () => {
  alert("Supabase Google OAuth will connect here once your Supabase project is configured.");
});

renderAssignments();
renderUnits();
renderStudents();
renderLibrary();
renderPreview();
setView(getActiveView());
