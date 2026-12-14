# Web Forms Builder for Visual Studio 2017

Download WebFormsBuilder_VS2017.vsix from Releases. Close Visual Studio, double-click the VSIX, then open Tools > Tao bai Web Forms.

Generates three Web Forms samples: Ban Hang, Dien Thoai and Can Ho, with MasterPage, CSS, xuly.cs, SQL and populated LocalDB MDF files. Page code uses direct SQL without schema.json or a generic mapping runtime. Includes a configurable Responses API chat.

Requires Visual Studio 2017 with ASP.NET web development, a .NET Framework targeting pack, and LocalDB 2016 or later to run the generated sample.

No API credentials are included. Enter your own Base URL, model and API key in Chat configuration. Keys are protected with Windows DPAPI per user; chat history is held in memory only.

Tested on one Windows computer; other physical machines have not yet been verified.
