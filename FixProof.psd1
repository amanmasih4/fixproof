@{
    RootModule        = 'FixProof.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = '5d0a3b52-6d0e-4c1c-9f0e-2f4c7a1b8e36'
    Author            = 'Aman Masih'
    Description       = 'Breaks common Windows things on a test machine, fixes them, and proves the fix.'
    PowerShellVersion = '5.1'
    FunctionsToExport = 'Get-FixProofScenario', 'Invoke-FixProof', 'Start-Ticket', 'Get-TicketHint', 'Submit-Ticket', 'Stop-Ticket', 'Export-HelpArticle'
    CmdletsToExport   = @()
    AliasesToExport   = @()
    VariablesToExport = @()
    PrivateData       = @{ PSData = @{ LicenseUri = 'https://github.com/amanmasih4/fixproof/blob/main/LICENSE'; ProjectUri = 'https://github.com/amanmasih4/fixproof' } }
}
