Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ========== СОЗДАЕМ ГЛАВНУЮ ФОРМУ ==========
$mainForm = New-Object System.Windows.Forms.Form
$mainForm.Text = "PowerShell Busy Board v1.0"
$mainForm.Size = New-Object System.Drawing.Size(900, 760)
$mainForm.StartPosition = "CenterScreen"
$mainForm.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$mainForm.BackColor = [System.Drawing.Color]::White
$mainForm.MinimumSize = New-Object System.Drawing.Size(900, 760)

# ========== ГЛАВНОЕ МЕНЮ ==========
$menuStrip = New-Object System.Windows.Forms.MenuStrip
$menuStrip.BackColor = [System.Drawing.Color]::AliceBlue

# Меню "File" (Файл)
$fileMenu = New-Object System.Windows.Forms.ToolStripMenuItem
$fileMenu.Text = "File"

# Подменю "Export" (Экспорт)
$exportMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$exportMenuItem.Text = "Export settings"
$exportMenuItem.ShortcutKeys = "Control", "E"
$exportMenuItem.Add_Click({
    $saveDialog = New-Object System.Windows.Forms.SaveFileDialog
    $saveDialog.Filter = "Text files (*.txt)|*.txt|All files (*.*)|*.*"
    $saveDialog.FileName = "BusyBoard_Settings_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"
    
    if ($saveDialog.ShowDialog() -eq "OK") {
        $settings = @()
        $settings += "=== PowerShell Busy Board Export ==="
        $settings += "Export date: $(Get-Date)"
        $settings += "Text: $($textBox1.Text)"
        $settings += "CheckBox: $($checkBox1.Checked)"
        $settings += "Radio1: $($radio1.Checked)"
        $settings += "Radio2: $($radio2.Checked)"
        $settings += "City: $($comboBox1.SelectedItem)"
        $settings += "Selected in ListBox: $($listBox1.SelectedItems.Count)"
        $settings += "TrackBar value: $($trackBar1.Value)"
        $settings += "Date: $($dateTimePicker.Value.ToString('dd.MM.yyyy'))"
        $settings += "Number: $($numericUpDown.Value)"
        $settings += "Color RGB: $($redTrack.Value), $($greenTrack.Value), $($blueTrack.Value)"
        
        $settings | Out-File -FilePath $saveDialog.FileName -Encoding UTF8
        [System.Windows.Forms.MessageBox]::Show("Settings exported to:`n$($saveDialog.FileName)", "Export completed")
    }
})

# Подменю "Import" (Импорт)
$importMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$importMenuItem.Text = "Import settings"
$importMenuItem.ShortcutKeys = "Control", "I"
$importMenuItem.Add_Click({
    $openDialog = New-Object System.Windows.Forms.OpenFileDialog
    $openDialog.Filter = "Text files (*.txt)|*.txt|All files (*.*)|*.*"
    $openDialog.Title = "Select settings file"
    
    if ($openDialog.ShowDialog() -eq "OK") {
        try {
            $content = Get-Content -Path $openDialog.FileName -Encoding UTF8
            
            foreach ($line in $content) {
                if ($line -match "^Text: (.+)$") {
                    $textBox1.Text = $matches[1]
                }
                elseif ($line -match "^CheckBox: (.+)$") {
                    $checkBox1.Checked = [System.Convert]::ToBoolean($matches[1])
                }
                elseif ($line -match "^Radio1: (.+)$") {
                    $radio1.Checked = [System.Convert]::ToBoolean($matches[1])
                }
                elseif ($line -match "^Radio2: (.+)$") {
                    $radio2.Checked = [System.Convert]::ToBoolean($matches[1])
                }
                elseif ($line -match "^City: (.+)$") {
                    $comboBox1.SelectedItem = $matches[1]
                }
                elseif ($line -match "^TrackBar value: (\d+)$") {
                    $trackBar1.Value = [int]$matches[1]
                }
                elseif ($line -match "^Date: (.+)$") {
                    try {
                        $dateTimePicker.Value = [DateTime]::ParseExact($matches[1], 'dd.MM.yyyy', $null)
                    }
                    catch {}
                }
                elseif ($line -match "^Number: (.+)$") {
                    $numericUpDown.Value = [decimal]$matches[1]
                }
                elseif ($line -match "^Color RGB: (\d+), (\d+), (\d+)$") {
                    $redTrack.Value = [int]$matches[1]
                    $greenTrack.Value = [int]$matches[2]
                    $blueTrack.Value = [int]$matches[3]
                }
            }
            
            [System.Windows.Forms.MessageBox]::Show("Settings imported successfully from:`n$($openDialog.FileName)", "Import completed")
        }
        catch {
            [System.Windows.Forms.MessageBox]::Show("Error importing settings: $($_.Exception.Message)", "Import error", "OK", "Error")
        }
    }
})

# Подменю "Reset" (Сброс)
$resetMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$resetMenuItem.Text = "Reset all"
$resetMenuItem.ShortcutKeys = "Control", "R"
$resetMenuItem.Add_Click({
    $result = [System.Windows.Forms.MessageBox]::Show(
        "Are you sure you want to reset all settings?",
        "Reset confirmation",
        "YesNo",
        "Question"
    )
    
    if ($result -eq "Yes") {
        $textBox1.Text = "Example text"
        $checkBox1.Checked = $false
        $radio1.Checked = $false
        $radio2.Checked = $false
        $comboBox1.SelectedIndex = 0
        $listBox1.ClearSelected()
        $trackBar1.Value = 50
        $progress1.Value = 75
        $dateTimePicker.Value = [DateTime]::Now
        $numericUpDown.Value = 50
        $redTrack.Value = 100
        $greenTrack.Value = 150
        $blueTrack.Value = 200
        $pictureBox.Image = $null
        $pictureBox.BackColor = [System.Drawing.Color]::LightGray
        $statusLabel.Text = "PowerShell Busy Board v1.0 | All settings reset!"
    }
})

# Разделитель
$separator1 = New-Object System.Windows.Forms.ToolStripSeparator

# Подменю "Exit" (Выход)
$exitMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$exitMenuItem.Text = "Exit"
$exitMenuItem.ShortcutKeys = "Alt", "F4"
$exitMenuItem.Add_Click({
    $clockTimer.Stop()
    if ($timer.Enabled) { $timer.Stop() }
    $mainForm.Close()
})

# Добавляем элементы в меню "File"
$fileMenu.DropDownItems.AddRange(@($exportMenuItem, $importMenuItem, $resetMenuItem, $separator1, $exitMenuItem))

# Меню "View" (Вид)
$viewMenu = New-Object System.Windows.Forms.ToolStripMenuItem
$viewMenu.Text = "View"

# Подменю для вкладок
$tab1MenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$tab1MenuItem.Text = "Tab: Basic"
$tab1MenuItem.Checked = $true
$tab1MenuItem.Add_Click({
    $tabControl.SelectedTab = $tabPage1
    $tab1MenuItem.Checked = $true
    $tab2MenuItem.Checked = $false
    $tab3MenuItem.Checked = $false
})

$tab2MenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$tab2MenuItem.Text = "Tab: Advanced"
$tab2MenuItem.Checked = $false
$tab2MenuItem.Add_Click({
    $tabControl.SelectedTab = $tabPage2
    $tab1MenuItem.Checked = $false
    $tab2MenuItem.Checked = $true
    $tab3MenuItem.Checked = $false
})

$tab3MenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$tab3MenuItem.Text = "Tab: Tools"
$tab3MenuItem.Checked = $false
$tab3MenuItem.Add_Click({
    $tabControl.SelectedTab = $tabPage3
    $tab1MenuItem.Checked = $false
    $tab2MenuItem.Checked = $false
    $tab3MenuItem.Checked = $true
})

# Разделитель
$separator2 = New-Object System.Windows.Forms.ToolStripSeparator

# Подменю "Full screen" (Полный экран)
$fullScreenMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$fullScreenMenuItem.Text = "Full screen"
$fullScreenMenuItem.CheckOnClick = $true
$fullScreenMenuItem.Add_Click({
    if ($fullScreenMenuItem.Checked) {
        $mainForm.WindowState = "Maximized"
    } else {
        $mainForm.WindowState = "Normal"
    }
})

# Добавляем элементы в меню "View"
$viewMenu.DropDownItems.AddRange(@($tab1MenuItem, $tab2MenuItem, $tab3MenuItem, $separator2, $fullScreenMenuItem))

# Меню "Tools" (Инструменты)
$toolsMenu = New-Object System.Windows.Forms.ToolStripMenuItem
$toolsMenu.Text = "Tools"

# Подменю "System information" (Информация о системе)
$sysInfoMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$sysInfoMenuItem.Text = "System information"
$sysInfoMenuItem.Add_Click({
    $info = @()
    $info += "Computer name: $($env:COMPUTERNAME)"
    $info += "User: $($env:USERNAME)"
    $info += "PowerShell version: $($PSVersionTable.PSVersion)"
    $info += "OS: $([System.Environment]::OSVersion.VersionString)"
    $info += "Processors: $(Get-WmiObject Win32_ComputerSystem | Select-Object -ExpandProperty NumberOfLogicalProcessors)"
    
    [System.Windows.Forms.MessageBox]::Show($info -join "`n", "System information")
})

# Подменю "Calculator" (Калькулятор)
$calcMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$calcMenuItem.Text = "Calculator"
$calcMenuItem.ShortcutKeys = "Control", "K"
$calcMenuItem.Add_Click({
    # Фокусируемся на вкладке с инструментами и активируем калькулятор
    $tabControl.SelectedTab = $tabPage3
    $calcTextBox.Focus()
    $calcTextBox.SelectAll()
})

# Подменю "Color generator" (Генератор цветов)
$colorMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$colorMenuItem.Text = "Color generator"
$colorMenuItem.Add_Click({
    $tabControl.SelectedTab = $tabPage3
})

# Добавляем элементы в меню "Tools"
$toolsMenu.DropDownItems.AddRange(@($sysInfoMenuItem, $calcMenuItem, $colorMenuItem))

# Меню "Help" (Справка)
$helpMenu = New-Object System.Windows.Forms.ToolStripMenuItem
$helpMenu.Text = "Help"

# Подменю "About" (О программе)
$aboutMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$aboutMenuItem.Text = "About"
$aboutMenuItem.Add_Click({
    $aboutText = @"
PowerShell Busy Board v1.0

Interactive demonstration of Windows Forms elements
in PowerShell 5.1.

Author: System Administrator
Creation date: $(Get-Date -Format 'dd.MM.yyyy')

Features:
• Demonstration of all controls
• Interactive examples
• Useful tools
• Export/Import settings

Use menu for quick access
to program functions.
"@
    [System.Windows.Forms.MessageBox]::Show($aboutText, "About")
})

# Подменю "Quick help" (Быстрая справка)
$quickHelpMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
$quickHelpMenuItem.Text = "Quick help"
$quickHelpMenuItem.ShortcutKeys = "F1"
$quickHelpMenuItem.Add_Click({
    $helpText = @"
POWERSHELL BUSY BOARD v1.0

This is an interactive demonstration of all
Windows Forms elements in PowerShell 5.1.

Use tabs for navigation:
🎯 Basic - basic controls
⚙ Advanced - complex elements
🛠 Tools - useful utilities

'Export' button saves your settings
to a text file.
'Import' button loads settings from file.

Hotkeys:
F1 - Help
Ctrl+E - Export
Ctrl+I - Import
Ctrl+R - Reset
Ctrl+K - Calculator
Alt+F4 - Exit
"@
    [System.Windows.Forms.MessageBox]::Show($helpText, "Help")
})

# Добавляем элементы в меню "Help"
$helpMenu.DropDownItems.AddRange(@($quickHelpMenuItem, $aboutMenuItem))

# Добавляем все меню в MenuStrip
$menuStrip.Items.AddRange(@($fileMenu, $viewMenu, $toolsMenu, $helpMenu))

# Добавляем MenuStrip в форму
$mainForm.Controls.Add($menuStrip)

# ========== ЗАГОЛОВОК ==========
$titleLabel = New-Object System.Windows.Forms.Label
$titleLabel.Text = "POWERSHELL BUSY BOARD"
$titleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
$titleLabel.ForeColor = [System.Drawing.Color]::DarkBlue
$titleLabel.Location = New-Object System.Drawing.Point(20, 40)
$titleLabel.AutoSize = $true
$mainForm.Controls.Add($titleLabel)

$subtitleLabel = New-Object System.Windows.Forms.Label
$subtitleLabel.Text = "Interactive demonstration of Windows Forms elements"
$subtitleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$subtitleLabel.ForeColor = [System.Drawing.Color]::Gray
$subtitleLabel.Location = New-Object System.Drawing.Point(22, 75)
$subtitleLabel.AutoSize = $true
$mainForm.Controls.Add($subtitleLabel)

# ========== ВКЛАДКИ (TabControl) ==========
$tabControl = New-Object System.Windows.Forms.TabControl
$tabControl.Location = New-Object System.Drawing.Point(15, 110)
$tabControl.Size = New-Object System.Drawing.Size(860, 585)

# ========== ВКЛАДКА 1: ОСНОВНЫЕ ЭЛЕМЕНТЫ ==========
$tabPage1 = New-Object System.Windows.Forms.TabPage
$tabPage1.Text = " 🎯 Basic"
$tabPage1.BackColor = [System.Drawing.Color]::White

# Заголовок вкладки
$label1 = New-Object System.Windows.Forms.Label
$label1.Text = "Basic controls"
$label1.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$label1.Location = New-Object System.Drawing.Point(20, 20)
$label1.AutoSize = $true
$tabPage1.Controls.Add($label1)

# Текстовое поле
$textBox1 = New-Object System.Windows.Forms.TextBox
$textBox1.Location = New-Object System.Drawing.Point(20, 70)
$textBox1.Size = New-Object System.Drawing.Size(250, 25)
$textBox1.Text = "Example text"
$tabPage1.Controls.Add($textBox1)

# Кнопка
$button1 = New-Object System.Windows.Forms.Button
$button1.Text = "Show text"
$button1.Location = New-Object System.Drawing.Point(280, 70)
$button1.Size = New-Object System.Drawing.Size(150, 30)
$button1.Add_Click({
    [System.Windows.Forms.MessageBox]::Show("Text: $($textBox1.Text)", "Information")
})
$tabPage1.Controls.Add($button1)

# CheckBox
$checkBox1 = New-Object System.Windows.Forms.CheckBox
$checkBox1.Text = "Enable function"
$checkBox1.Location = New-Object System.Drawing.Point(20, 120)
$checkBox1.AutoSize = $true
$tabPage1.Controls.Add($checkBox1)

# RadioButtons
$radioLabel = New-Object System.Windows.Forms.Label
$radioLabel.Text = "Select option:"
$radioLabel.Location = New-Object System.Drawing.Point(20, 170)
$radioLabel.AutoSize = $true
$tabPage1.Controls.Add($radioLabel)

$radio1 = New-Object System.Windows.Forms.RadioButton
$radio1.Text = "Option A"
$radio1.Location = New-Object System.Drawing.Point(40, 200)
$radio1.AutoSize = $true
$tabPage1.Controls.Add($radio1)

$radio2 = New-Object System.Windows.Forms.RadioButton
$radio2.Text = "Option B"
$radio2.Location = New-Object System.Drawing.Point(40, 230)
$radio2.AutoSize = $true
$tabPage1.Controls.Add($radio2)

# ComboBox
$comboBox1 = New-Object System.Windows.Forms.ComboBox
$comboBox1.Location = New-Object System.Drawing.Point(20, 280)
$comboBox1.Size = New-Object System.Drawing.Size(200, 25)
$comboBox1.Items.AddRange(@("Moscow", "Saint Petersburg", "Novosibirsk", "Yekaterinburg", "Kazan"))
$comboBox1.SelectedIndex = 0
$tabPage1.Controls.Add($comboBox1)

# ListBox
$listBox1 = New-Object System.Windows.Forms.ListBox
$listBox1.Location = New-Object System.Drawing.Point(240, 200)
$listBox1.Size = New-Object System.Drawing.Size(200, 120)
$listBox1.SelectionMode = "MultiExtended"
1..10 | ForEach-Object { [void]$listBox1.Items.Add("Item $_") }
$tabPage1.Controls.Add($listBox1)

# ProgressBar
$progress1 = New-Object System.Windows.Forms.ProgressBar
$progress1.Location = New-Object System.Drawing.Point(20, 350)
$progress1.Size = New-Object System.Drawing.Size(420, 25)
$progress1.Value = 50
$tabPage1.Controls.Add($progress1)

# TrackBar
$trackBar1 = New-Object System.Windows.Forms.TrackBar
$trackBar1.Location = New-Object System.Drawing.Point(20, 400)
$trackBar1.Size = New-Object System.Drawing.Size(420, 50)
$trackBar1.Minimum = 0
$trackBar1.Maximum = 100
$trackBar1.Value = 50
$trackBar1.TickFrequency = 10
$trackBar1.Add_ValueChanged({
    $progress1.Value = $trackBar1.Value
})
$tabPage1.Controls.Add($trackBar1)

$tabControl.Controls.Add($tabPage1)

# ========== ВКЛАДКА 2: ПРОДВИНУТЫЕ ЭЛЕМЕНТЫ ==========
$tabPage2 = New-Object System.Windows.Forms.TabPage
$tabPage2.Text = " ⚙ Advanced"
$tabPage2.BackColor = [System.Drawing.Color]::White

# Заголовок вкладки
$label2 = New-Object System.Windows.Forms.Label
$label2.Text = "Advanced controls"
$label2.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$label2.Location = New-Object System.Drawing.Point(20, 20)
$label2.AutoSize = $true
$tabPage2.Controls.Add($label2)

# DataGridView
$dataGridLabel = New-Object System.Windows.Forms.Label
$dataGridLabel.Text = "Data table (DataGridView):"
$dataGridLabel.Location = New-Object System.Drawing.Point(20, 60)
$dataGridLabel.AutoSize = $true
$tabPage2.Controls.Add($dataGridLabel)

$dataGridView = New-Object System.Windows.Forms.DataGridView
$dataGridView.Location = New-Object System.Drawing.Point(20, 90)
$dataGridView.Size = New-Object System.Drawing.Size(750, 150)
$dataGridView.ColumnCount = 4
$dataGridView.Columns[0].Name = "ID"
$dataGridView.Columns[1].Name = "Name"
$dataGridView.Columns[2].Name = "Position"
$dataGridView.Columns[3].Name = "Salary"
[void]$dataGridView.Rows.Add("1", "Ivan Petrov", "Developer", "120000")
[void]$dataGridView.Rows.Add("2", "Maria Sidorova", "Designer", "95000")
[void]$dataGridView.Rows.Add("3", "Alexey Ivanov", "Manager", "110000")
[void]$dataGridView.Rows.Add("4", "Olga Smirnova", "Tester", "85000")
$dataGridView.AutoSizeColumnsMode = "Fill"
$tabPage2.Controls.Add($dataGridView)

# TreeView
$treeLabel = New-Object System.Windows.Forms.Label
$treeLabel.Text = "Tree elements (TreeView):"
$treeLabel.Location = New-Object System.Drawing.Point(20, 260)
$treeLabel.AutoSize = $true
$tabPage2.Controls.Add($treeLabel)

$treeView = New-Object System.Windows.Forms.TreeView
$treeView.Location = New-Object System.Drawing.Point(20, 290)
$treeView.Size = New-Object System.Drawing.Size(350, 200)
$rootNode = New-Object System.Windows.Forms.TreeNode("Computer")
$driveC = New-Object System.Windows.Forms.TreeNode("Drive C:")
$driveD = New-Object System.Windows.Forms.TreeNode("Drive D:")
$folderDocs = New-Object System.Windows.Forms.TreeNode("Documents")
$folderImages = New-Object System.Windows.Forms.TreeNode("Images")
[void]$driveC.Nodes.Add($folderDocs)
[void]$driveC.Nodes.Add($folderImages)
[void]$rootNode.Nodes.Add($driveC)
[void]$rootNode.Nodes.Add($driveD)
[void]$treeView.Nodes.Add($rootNode)
$treeView.ExpandAll()
$tabPage2.Controls.Add($treeView)

# DateTimePicker
$dateLabel = New-Object System.Windows.Forms.Label
$dateLabel.Text = "Date selection:"
$dateLabel.Location = New-Object System.Drawing.Point(400, 260)
$dateLabel.AutoSize = $true
$tabPage2.Controls.Add($dateLabel)

$dateTimePicker = New-Object System.Windows.Forms.DateTimePicker
$dateTimePicker.Location = New-Object System.Drawing.Point(400, 290)
$dateTimePicker.Size = New-Object System.Drawing.Size(200, 25)
$dateTimePicker.Format = "Long"
$tabPage2.Controls.Add($dateTimePicker)

# NumericUpDown
$numericLabel = New-Object System.Windows.Forms.Label
$numericLabel.Text = "Numeric field:"
$numericLabel.Location = New-Object System.Drawing.Point(400, 325)
$numericLabel.AutoSize = $true
$tabPage2.Controls.Add($numericLabel)

$numericUpDown = New-Object System.Windows.Forms.NumericUpDown
$numericUpDown.Location = New-Object System.Drawing.Point(400, 350)
$numericUpDown.Size = New-Object System.Drawing.Size(120, 25)
$numericUpDown.Minimum = 0
$numericUpDown.Maximum = 100
$numericUpDown.Value = 50
$numericUpDown.Increment = 5
$tabPage2.Controls.Add($numericUpDown)

# PictureBox
$pictureLabel = New-Object System.Windows.Forms.Label
$pictureLabel.Text = "Image (PictureBox):"
$pictureLabel.Location = New-Object System.Drawing.Point(400, 390)
$pictureLabel.AutoSize = $true
$tabPage2.Controls.Add($pictureLabel)

$pictureBox = New-Object System.Windows.Forms.PictureBox
$pictureBox.Location = New-Object System.Drawing.Point(400, 420)
$pictureBox.Size = New-Object System.Drawing.Size(200, 100)
$pictureBox.BorderStyle = "FixedSingle"
$pictureBox.BackColor = [System.Drawing.Color]::LightGray
$bitmap = New-Object System.Drawing.Bitmap(200, 100)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.Clear([System.Drawing.Color]::LightBlue)
$graphics.DrawString("PictureBox", 
    (New-Object System.Drawing.Font("Arial", 16)), 
    [System.Drawing.Brushes]::DarkBlue, 
    50, 30)
$pictureBox.Image = $bitmap

# Кнопка для загрузки изображения
$loadImageButton = New-Object System.Windows.Forms.Button
$loadImageButton.Text = "Load image"
$loadImageButton.Location = New-Object System.Drawing.Point(400, 525)
$loadImageButton.Size = New-Object System.Drawing.Size(100, 25)
$loadImageButton.Add_Click({
    $openFileDialog = New-Object System.Windows.Forms.OpenFileDialog
    $openFileDialog.Filter = "Image files (*.bmp;*.jpg;*.jpeg;*.png;*.gif)|*.bmp;*.jpg;*.jpeg;*.png;*.gif|All files (*.*)|*.*"
    $openFileDialog.Title = "Select image file"
    
    if ($openFileDialog.ShowDialog() -eq "OK") {
        try {
            # Загружаем изображение
            $image = [System.Drawing.Image]::FromFile($openFileDialog.FileName)
            
            # Масштабируем изображение под размер PictureBox
            $pictureBox.SizeMode = "Zoom"
            $pictureBox.Image = $image
        }
        catch {
            [System.Windows.Forms.MessageBox]::Show("Error loading image: $($_.Exception.Message)", "Error", "OK", "Error")
        }
    }
})

# Кнопка для очистки изображения
$clearImageButton = New-Object System.Windows.Forms.Button
$clearImageButton.Text = "Clear image"
$clearImageButton.Location = New-Object System.Drawing.Point(510, 525)
$clearImageButton.Size = New-Object System.Drawing.Size(90, 25)
$clearImageButton.Add_Click({
    $pictureBox.Image = $null
    $pictureBox.BackColor = [System.Drawing.Color]::LightGray
})

$tabPage2.Controls.Add($pictureBox)
$tabPage2.Controls.Add($loadImageButton)
$tabPage2.Controls.Add($clearImageButton)

# RichTextBox
$richTextLabel = New-Object System.Windows.Forms.Label
$richTextLabel.Text = "RichTextBox:"
$richTextLabel.Location = New-Object System.Drawing.Point(620, 260)
$richTextLabel.AutoSize = $true
$tabPage2.Controls.Add($richTextLabel)

$richTextBox = New-Object System.Windows.Forms.RichTextBox
$richTextBox.Location = New-Object System.Drawing.Point(620, 290)
$richTextBox.Size = New-Object System.Drawing.Size(150, 100)
$richTextBox.Text = "This is text `nwith formatting`nYou can use`ndifferent styles"
$tabPage2.Controls.Add($richTextBox)

# ProgressBar с таймером
$progressLabel = New-Object System.Windows.Forms.Label
$progressLabel.Text = "ProgressBar + Timer:"
$progressLabel.Location = New-Object System.Drawing.Point(620, 420)
$progressLabel.AutoSize = $true
$tabPage2.Controls.Add($progressLabel)

$progressBar2 = New-Object System.Windows.Forms.ProgressBar
$progressBar2.Location = New-Object System.Drawing.Point(620, 450)
$progressBar2.Size = New-Object System.Drawing.Size(150, 25)
$progressBar2.Value = 0
$tabPage2.Controls.Add($progressBar2)

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 200
$timer.Add_Tick({
    if ($progressBar2.Value -lt 100) {
        $progressBar2.Value += 10
    } else {
        $progressBar2.Value = 0
    }
})

$timerButton = New-Object System.Windows.Forms.Button
$timerButton.Text = "Start timer"
$timerButton.Location = New-Object System.Drawing.Point(620, 480)
$timerButton.Size = New-Object System.Drawing.Size(150, 30)
$timerButton.Add_Click({
    if ($timer.Enabled) {
        $timer.Stop()
        $timerButton.Text = "Start timer"
    } else {
        $timer.Start()
        $timerButton.Text = "Stop timer"
    }
})
$tabPage2.Controls.Add($timerButton)

$tabControl.Controls.Add($tabPage2)

# ========== ВКЛАДКА 3: ИНСТРУМЕНТЫ ==========
$tabPage3 = New-Object System.Windows.Forms.TabPage
$tabPage3.Text = " 🛠 Tools"
$tabPage3.BackColor = [System.Drawing.Color]::White

# Заголовок вкладки
$toolsLabel = New-Object System.Windows.Forms.Label
$toolsLabel.Text = "Useful tools for PowerShell"
$toolsLabel.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$toolsLabel.Location = New-Object System.Drawing.Point(20, 20)
$toolsLabel.AutoSize = $true
$tabPage3.Controls.Add($toolsLabel)

# Информация о системе
$systemGroup = New-Object System.Windows.Forms.GroupBox
$systemGroup.Text = "System information"
$systemGroup.Location = New-Object System.Drawing.Point(20, 60)
$systemGroup.Size = New-Object System.Drawing.Size(400, 150)

$systemInfoButton = New-Object System.Windows.Forms.Button
$systemInfoButton.Text = "Get information"
$systemInfoButton.Location = New-Object System.Drawing.Point(20, 30)
$systemInfoButton.Size = New-Object System.Drawing.Size(150, 30)
$systemInfoButton.Add_Click({
    $info = @()
    $info += "Computer name: $($env:COMPUTERNAME)"
    $info += "User: $($env:USERNAME)"
    $info += "PowerShell version: $($PSVersionTable.PSVersion)"
    $info += "OS: $([System.Environment]::OSVersion.VersionString)"
    $info += "Processors: $(Get-WmiObject Win32_ComputerSystem | Select-Object -ExpandProperty NumberOfLogicalProcessors)"
    
    [System.Windows.Forms.MessageBox]::Show($info -join "`n", "System information")
})
$systemGroup.Controls.Add($systemInfoButton)
$tabPage3.Controls.Add($systemGroup)

# Калькулятор
$calcGroup = New-Object System.Windows.Forms.GroupBox
$calcGroup.Text = "Simple calculator"
$calcGroup.Location = New-Object System.Drawing.Point(20, 220)
$calcGroup.Size = New-Object System.Drawing.Size(400, 200)

$calcLabel = New-Object System.Windows.Forms.Label
$calcLabel.Text = "Enter expression (e.g.: 5 + 3 * 2):"
$calcLabel.Location = New-Object System.Drawing.Point(20, 30)
$calcLabel.AutoSize = $true
$calcGroup.Controls.Add($calcLabel)

$calcTextBox = New-Object System.Windows.Forms.TextBox
$calcTextBox.Location = New-Object System.Drawing.Point(20, 60)
$calcTextBox.Size = New-Object System.Drawing.Size(350, 25)
$calcTextBox.Text = "2 + 2 * 2"
$calcGroup.Controls.Add($calcTextBox)

$calcButton = New-Object System.Windows.Forms.Button
$calcButton.Text = "Calculate"
$calcButton.Location = New-Object System.Drawing.Point(20, 100)
$calcButton.Size = New-Object System.Drawing.Size(100, 30)
$calcButton.Add_Click({
    try {
        $result = Invoke-Expression $calcTextBox.Text
        $calcResultLabel.Text = "Result: $result"
        $calcResultLabel.ForeColor = [System.Drawing.Color]::Green
    }
    catch {
        $calcResultLabel.Text = "Expression error!"
        $calcResultLabel.ForeColor = [System.Drawing.Color]::Red
    }
})
$calcGroup.Controls.Add($calcButton)

$calcResultLabel = New-Object System.Windows.Forms.Label
$calcResultLabel.Text = "Result:"
$calcResultLabel.Location = New-Object System.Drawing.Point(130, 105)
$calcResultLabel.AutoSize = $true
$calcGroup.Controls.Add($calcResultLabel)
$tabPage3.Controls.Add($calcGroup)

# Генератор цветов
$colorGroup = New-Object System.Windows.Forms.GroupBox
$colorGroup.Text = "Color generator"
$colorGroup.Location = New-Object System.Drawing.Point(440, 60)
$colorGroup.Size = New-Object System.Drawing.Size(380, 220)

$colorPreview = New-Object System.Windows.Forms.Panel
$colorPreview.Location = New-Object System.Drawing.Point(20, 30)
$colorPreview.Size = New-Object System.Drawing.Size(100, 100)
$colorPreview.BackColor = [System.Drawing.Color]::FromArgb(255, 100, 150, 200)
$colorGroup.Controls.Add($colorPreview)

# Функция обновления цвета
$updateColorPreview = {
    $r = $redTrack.Value
    $g = $greenTrack.Value
    $b = $blueTrack.Value
    $colorPreview.BackColor = [System.Drawing.Color]::FromArgb(255, $r, $g, $b)
    $colorValueLabel.Text = "RGB($r, $g, $b)"
}

# Красный канал
$redLabel = New-Object System.Windows.Forms.Label
$redLabel.Text = "Red (R):"
$redLabel.Location = New-Object System.Drawing.Point(140, 20)
$redLabel.AutoSize = $true
$colorGroup.Controls.Add($redLabel)

$redTrack = New-Object System.Windows.Forms.TrackBar
$redTrack.Location = New-Object System.Drawing.Point(140, 40)
$redTrack.Size = New-Object System.Drawing.Size(200, 50)
$redTrack.Minimum = 0
$redTrack.Maximum = 255
$redTrack.Value = 100
$redTrack.TickFrequency = 25
$redTrack.Add_ValueChanged($updateColorPreview)
$colorGroup.Controls.Add($redTrack)

# Зеленый канал
$greenLabel = New-Object System.Windows.Forms.Label
$greenLabel.Text = "Green (G):"
$greenLabel.Location = New-Object System.Drawing.Point(140, 80)
$greenLabel.AutoSize = $true
$colorGroup.Controls.Add($greenLabel)

$greenTrack = New-Object System.Windows.Forms.TrackBar
$greenTrack.Location = New-Object System.Drawing.Point(140, 100)
$greenTrack.Size = New-Object System.Drawing.Size(200, 50)
$greenTrack.Minimum = 0
$greenTrack.Maximum = 255
$greenTrack.Value = 150
$greenTrack.TickFrequency = 25
$greenTrack.Add_ValueChanged($updateColorPreview)
$colorGroup.Controls.Add($greenTrack)

# Синий канал
$blueLabel = New-Object System.Windows.Forms.Label
$blueLabel.Text = "Blue (B):"
$blueLabel.Location = New-Object System.Drawing.Point(140, 140)
$blueLabel.AutoSize = $true
$colorGroup.Controls.Add($blueLabel)

$blueTrack = New-Object System.Windows.Forms.TrackBar
$blueTrack.Location = New-Object System.Drawing.Point(140, 160)
$blueTrack.Size = New-Object System.Drawing.Size(200, 50)
$blueTrack.Minimum = 0
$blueTrack.Maximum = 255
$blueTrack.Value = 200
$blueTrack.TickFrequency = 25
$blueTrack.Add_ValueChanged($updateColorPreview)
$colorGroup.Controls.Add($blueTrack)

$colorValueLabel = New-Object System.Windows.Forms.Label
$colorValueLabel.Text = "RGB(100, 150, 200)"
$colorValueLabel.Location = New-Object System.Drawing.Point(20, 135)
$colorValueLabel.AutoSize = $true
$colorGroup.Controls.Add($colorValueLabel)

$tabPage3.Controls.Add($colorGroup)

# Строка состояния
$statusStrip = New-Object System.Windows.Forms.StatusStrip
$statusLabel = New-Object System.Windows.Forms.ToolStripStatusLabel
$statusLabel.Text = "PowerShell Busy Board v1.0 | Ready to work!"
[void]$statusStrip.Items.Add($statusLabel)

$timeLabel = New-Object System.Windows.Forms.ToolStripStatusLabel
$timeLabel.Text = [DateTime]::Now.ToString("HH:mm:ss")
$timeLabel.Alignment = "Right"
[void]$statusStrip.Items.Add($timeLabel)

# Таймер для часов
$clockTimer = New-Object System.Windows.Forms.Timer
$clockTimer.Interval = 1000
$clockTimer.Add_Tick({
    $timeLabel.Text = [DateTime]::Now.ToString("HH:mm:ss")
})
$clockTimer.Start()

$tabControl.Controls.Add($tabPage3)

# Обработчик переключения вкладок
$tabControl.Add_SelectedIndexChanged({
    $currentTab = $tabControl.SelectedTab.Text
    $statusLabel.Text = "PowerShell Busy Board v1.0 | Active tab: '$currentTab'"
    
    # Обновляем меню "View"
    $tab1MenuItem.Checked = ($tabControl.SelectedTab -eq $tabPage1)
    $tab2MenuItem.Checked = ($tabControl.SelectedTab -eq $tabPage2)
    $tab3MenuItem.Checked = ($tabControl.SelectedTab -eq $tabPage3)
})

# ========== КНОПКИ УПРАВЛЕНИЯ ==========
$buttonPanel = New-Object System.Windows.Forms.Panel
$buttonPanel.Location = New-Object System.Drawing.Point(15, 640)
$buttonPanel.Size = New-Object System.Drawing.Size(860, 40)
$buttonPanel.BackColor = [System.Drawing.Color]::AliceBlue

# Кнопка справки
$helpButton = New-Object System.Windows.Forms.Button
$helpButton.Text = "Help"
$helpButton.Location = New-Object System.Drawing.Point(10, 5)
$helpButton.Size = New-Object System.Drawing.Size(100, 30)
$helpButton.Add_Click({
    $quickHelpMenuItem.PerformClick()
})
$buttonPanel.Controls.Add($helpButton)

# Кнопка импорта
$importButton = New-Object System.Windows.Forms.Button
$importButton.Text = "Import"
$importButton.Location = New-Object System.Drawing.Point(120, 5)
$importButton.Size = New-Object System.Drawing.Size(100, 30)
$importButton.Add_Click({
    $importMenuItem.PerformClick()
})
$buttonPanel.Controls.Add($importButton)

# Кнопка экспорта
$exportButton = New-Object System.Windows.Forms.Button
$exportButton.Text = "Export"
$exportButton.Location = New-Object System.Drawing.Point(230, 5)
$exportButton.Size = New-Object System.Drawing.Size(100, 30)
$exportButton.Add_Click({
    $exportMenuItem.PerformClick()
})
$buttonPanel.Controls.Add($exportButton)

# Кнопка сброса
$resetButton = New-Object System.Windows.Forms.Button
$resetButton.Text = "Reset"
$resetButton.Location = New-Object System.Drawing.Point(340, 5)
$resetButton.Size = New-Object System.Drawing.Size(100, 30)
$resetButton.Add_Click({
    $resetMenuItem.PerformClick()
})
$buttonPanel.Controls.Add($resetButton)

# Кнопка выхода
$exitButton = New-Object System.Windows.Forms.Button
$exitButton.Text = "Exit"
$exitButton.Location = New-Object System.Drawing.Point(730, 5)
$exitButton.Size = New-Object System.Drawing.Size(120, 30)
$exitButton.BackColor = [System.Drawing.Color]::LightCoral
$exitButton.Add_Click({
    $exitMenuItem.PerformClick()
})
$buttonPanel.Controls.Add($exitButton)

# ========== ДОБАВЛЯЕМ ВСЕ ЭЛЕМЕНТЫ В ФОРМУ ==========
$mainForm.Controls.Add($tabControl)
$mainForm.Controls.Add($buttonPanel)
$mainForm.Controls.Add($statusStrip)

# ========== ЗАПУСК ФОРМЫ ==========

[System.Windows.Forms.Application]::Run($mainForm)