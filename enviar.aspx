<%@ Page Language="C#" %>
<%@ Import Namespace="System.Net.Mail" %>
<%@ Import Namespace="System.Web.Configuration" %>
<%@ Import Namespace="System.Text" %>
<script runat="server">
  protected void Page_Load(object sender, EventArgs e)
  {
    string redirectBase = "contacto.html";
    if (Request.UrlReferrer != null)
    {
      string refPath = Request.UrlReferrer.AbsolutePath;
      if (refPath.EndsWith("contacto_en.html")) redirectBase = "contacto_en.html";
      else if (refPath.EndsWith("contacto_eu.html")) redirectBase = "contacto_eu.html";
    }

    if (Request.HttpMethod != "POST")
    {
      Response.Redirect(redirectBase);
      return;
    }

    // Honeypot: si este campo llega relleno, es un bot. Simulamos exito sin enviar nada.
    if (!string.IsNullOrEmpty(Request.Form["botcheck"]))
    {
      Response.Redirect(redirectBase + "?enviado=1");
      return;
    }

    string name = Request.Form["name"] ?? "";
    string email = Request.Form["email"] ?? "";
    string phone = Request.Form["phone"] ?? "";
    string message = Request.Form["message"] ?? "";
    string[] areas = Request.Form.GetValues("areas_interes");

    // Filtros anti-spam: descarte silencioso (igual que el honeypot, no se avisa al bot).
    if (IsSpam(name, email, phone, message))
    {
      Response.Redirect(redirectBase + "?enviado=1");
      return;
    }

    if (string.IsNullOrWhiteSpace(name) || string.IsNullOrWhiteSpace(email) ||
        string.IsNullOrWhiteSpace(message) || areas == null || areas.Length == 0)
    {
      Response.Redirect(redirectBase + "?error=1");
      return;
    }

    try
    {
      var body = new StringBuilder();
      body.AppendLine("Nuevo mensaje desde el formulario de exdci-solutions.com");
      body.AppendLine();
      body.AppendLine("Nombre: " + name);
      body.AppendLine("Email: " + email);
      body.AppendLine("Telefono: " + phone);
      body.AppendLine("Areas de interes: " + string.Join(", ", areas));
      body.AppendLine();
      body.AppendLine("Mensaje:");
      body.AppendLine(message);

      string smtpUser = WebConfigurationManager.AppSettings["SmtpUser"];
      string smtpHost = WebConfigurationManager.AppSettings["SmtpHost"];
      int smtpPort = int.Parse(WebConfigurationManager.AppSettings["SmtpPort"]);
      string formRecipient = WebConfigurationManager.AppSettings["FormRecipient"];

      var mail = new MailMessage();
      mail.From = new MailAddress(smtpUser, "Formulario exdci-solutions.com");
      mail.To.Add(formRecipient);
      mail.ReplyToList.Add(new MailAddress(email, name));
      mail.Subject = "Nuevo mensaje desde exdci-solutions.com";
      mail.Body = body.ToString();

      // Rele SMTP local del propio servidor (igual que hacia CDONTS.NewMail en la web antigua):
      // no requiere autenticacion, el servicio local ya tiene permiso para repartir el correo.
      var client = new SmtpClient(smtpHost, smtpPort);
      client.UseDefaultCredentials = true;
      client.Send(mail);
    }
    catch (System.Threading.ThreadAbortException)
    {
      throw;
    }
    catch (Exception)
    {
      Response.Redirect(redirectBase + "?error=1");
      return;
    }

    Response.Redirect(redirectBase + "?enviado=1");
  }

  private static int CountUrls(string s)
  {
    if (string.IsNullOrEmpty(s)) return 0;
    string l = s.ToLowerInvariant();
    int n = 0, i = 0;
    while ((i = l.IndexOf("http://", i, StringComparison.Ordinal)) >= 0) { n++; i += 7; }
    i = 0;
    while ((i = l.IndexOf("https://", i, StringComparison.Ordinal)) >= 0) { n++; i += 8; }
    i = 0;
    while ((i = l.IndexOf("www.", i, StringComparison.Ordinal)) >= 0) { n++; i += 4; }
    return n;
  }

  private static bool PhoneOk(string p)
  {
    p = p.Trim();
    if (p.Length < 6 || p.Length > 25) return false;
    foreach (char c in p)
    {
      if (!(char.IsDigit(c) || c == '+' || c == '-' || c == ' ' || c == '(' || c == ')' || c == '.')) return false;
    }
    return true;
  }

  private static bool HasBlockChars(string s)
  {
    foreach (char c in s) { if (c >= '\u2580' && c <= '\u259F') return true; }
    return false;
  }

  private bool IsSpam(string name, string email, string phone, string message)
  {
    // 1) Tiempo de relleno medido por JavaScript en el navegador (minimo 4 s).
    long tt;
    if (!long.TryParse(Request.Form["tt"], out tt) || tt < 4000) return true;

    // 2) Enlaces: ninguno en nombre/email/telefono; como mucho 1 en el mensaje.
    if (CountUrls(name) > 0 || CountUrls(email) > 0 || CountUrls(phone) > 0) return true;
    if (CountUrls(message) > 1) return true;

    // 3) Telefono: solo digitos y signos habituales.
    if (!string.IsNullOrWhiteSpace(phone) && !PhoneOk(phone)) return true;

    // 4) Mensaje desmesurado o con bloques decorativos.
    if (message.Length > 3000 || HasBlockChars(message)) return true;

    return false;
  }</script>
