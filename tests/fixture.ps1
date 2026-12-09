$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$fixtureForm = New-Object System.Windows.Forms.Form
$fixtureForm.Text = 'Jev Cua connection test'
$fixtureForm.Size = New-Object System.Drawing.Size(420, 180)
$fixtureForm.StartPosition = 'CenterScreen'
$fixtureStatus = New-Object System.Windows.Forms.Label
$fixtureStatus.Text = 'Waiting for connection'
$fixtureStatus.Location = New-Object System.Drawing.Point(20, 20)
$fixtureStatus.Size = New-Object System.Drawing.Size(360, 30)
$fixtureConnect = New-Object System.Windows.Forms.Button
$fixtureConnect.Text = 'Connect'
$fixtureConnect.Location = New-Object System.Drawing.Point(20, 70)
$fixtureConnect.Add_Click({ $fixtureStatus.Text = 'Jev plus Cua connected' })
$fixtureCancel = New-Object System.Windows.Forms.Button
$fixtureCancel.Text = 'Cancel'
$fixtureCancel.Location = New-Object System.Drawing.Point(120, 70)
$fixtureCancel.Add_Click({ $fixtureStatus.Text = 'Cancelled' })
$fixtureForm.Controls.AddRange(@($fixtureStatus, $fixtureConnect, $fixtureCancel))
$fixtureTimer = New-Object System.Windows.Forms.Timer
$fixtureTimer.Interval = 60000
$fixtureTimer.Add_Tick({ $fixtureForm.Close() })
$fixtureTimer.Start()
try { [void]$fixtureForm.ShowDialog() } finally { $fixtureTimer.Dispose(); $fixtureForm.Dispose() }
