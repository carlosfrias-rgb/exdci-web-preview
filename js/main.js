(function () {
  var toggle = document.querySelector(".nav-toggle");
  var nav = document.querySelector(".main-nav");
  if (!toggle || !nav) return;

  toggle.addEventListener("click", function () {
    var open = nav.classList.toggle("open");
    toggle.setAttribute("aria-expanded", open ? "true" : "false");
  });

  nav.querySelectorAll("a").forEach(function (link) {
    link.addEventListener("click", function () {
      nav.classList.remove("open");
      toggle.setAttribute("aria-expanded", "false");
    });
  });

  document.querySelectorAll(".nav-caret").forEach(function (btn) {
    btn.addEventListener("click", function (e) {
      e.preventDefault();
      var item = btn.closest(".nav-item");
      var isOpen = item.classList.contains("open");
      document.querySelectorAll(".nav-item.open").forEach(function (other) {
        if (other !== item) other.classList.remove("open");
      });
      item.classList.toggle("open", !isOpen);
      btn.setAttribute("aria-expanded", String(!isOpen));
    });
  });

  document.addEventListener("click", function (e) {
    document.querySelectorAll(".nav-item.open").forEach(function (item) {
      if (!item.contains(e.target)) item.classList.remove("open");
    });
  });
})();

(function () {
  var interestBox = document.getElementById("interest-select");
  var form = document.querySelector(".contact-form");
  if (!interestBox || !form) return;

  var submitBtn = form.querySelector('button[type="submit"]');
  var summary = interestBox.querySelector("summary");
  var placeholder = interestBox.getAttribute("data-placeholder");
  var selectedLabel = interestBox.getAttribute("data-selected-label");
  var checkboxes = interestBox.querySelectorAll('input[type="checkbox"]');

  function updateInterestState() {
    var checkedCount = interestBox.querySelectorAll('input[type="checkbox"]:checked').length;
    submitBtn.disabled = checkedCount === 0;
    summary.textContent = checkedCount === 0 ? placeholder : checkedCount + " " + selectedLabel;
  }

  checkboxes.forEach(function (cb) {
    cb.addEventListener("change", updateInterestState);
  });

  updateInterestState();
})();

// Anti-spam: envia al servidor los ms transcurridos desde que se cargo la pagina.
// Un POST directo (sin ejecutar la pagina) llega sin este campo y se descarta.
(function () {
  var form = document.querySelector(".contact-form");
  if (!form) return;
  var field = form.querySelector('input[name="tt"]');
  if (!field) return;
  var loaded = Date.now();
  form.addEventListener("submit", function () {
    field.value = String(Date.now() - loaded);
  });
})();

(function () {
  var params = new URLSearchParams(location.search);
  var success = document.querySelector(".form-feedback-success");
  var error = document.querySelector(".form-feedback-error");
  if (params.get("enviado") === "1" && success) success.style.display = "block";
  if (params.get("error") === "1" && error) error.style.display = "block";
})();
