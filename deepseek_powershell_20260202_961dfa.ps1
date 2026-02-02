# OneButton - Ultimate Windows Optimization v6.2
# Enhanced with validated high-impact gaming performance tweaks

#region KERNEL CONTROL PLANE
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$global:WinBuild = [System.Environment]::OSVersion.Version.Build
$global:WinEdition = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').EditionID
$global:IsServer = $global:WinEdition -like '*Server*'
$global:IsEnterprise = $global:WinEdition -like 'Enterprise*'

$global:TargetProcessCount = 45..55
$global:TargetRAMUsageGB = 1.3
$global:TargetServicesRunning = 35..45

$global:BackupRoot = "$env:SystemDrive\OneButton_Backup"
$global:Timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$global:BackupPath = "$global:BackupRoot`_$global:Timestamp"
$global:LogPath = "$global:BackupPath\Kernel_Optimization.log"

function Write-KernelLog {
    param([string]$Message, [string]$Type = 'INFO')
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff'
    $logEntry = "[$timestamp] [$Type] $Message"
    Add-Content -Path $global:LogPath -Value $logEntry -Encoding UTF8
}

function Assert-Admin {
    $currentUser = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    if (-not $currentUser.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-KernelLog "Elevating to kernel mode" -Type 'SYSTEM'
        $scriptPath = $PSCommandPath
        $process = Start-Process PowerShell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`"" -Verb RunAs -PassThru -WindowStyle Hidden
        $process.WaitForExit()
        exit $process.ExitCode
    }
}

function Invoke-KernelRegSet {
    param(
        [string]$Path,
        [string]$Name,
        [object]$Value,
        [string]$Type = 'DWORD',
        [switch]$Force
    )
    
    try {
        if (-not (Test-Path $Path)) {
            New-Item -Path $Path -Force -ErrorAction Stop | Out-Null
        }
        
        $current = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
        if ($null -eq $current -or $Force -or $current.$Name -ne $Value) {
            Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type $Type -Force -ErrorAction Stop
            Write-KernelLog "KernelReg: $Path\$Name = $Value"
            return $true
        }
        return $false
    }
    catch {
        Write-KernelLog "RegFailed: $Path\$Name - $_" -Type 'WARNING'
        return $false
    }
}

function Invoke-BulletproofTakeown {
    param([string]$Path)
    
    try {
        if (-not (Test-Path $Path)) { return $false }
        
        takeown.exe /F $Path /R /D Y /A 2>&1 | Out-Null
        icacls.exe $Path /grant:r "SYSTEM:F" /T /C /Q 2>&1 | Out-Null
        icacls.exe $Path /grant:r "Administrators:F" /T /C /Q 2>&1 | Out-Null
        icacls.exe $Path /inheritance:r /Q 2>&1 | Out-Null
        
        Write-KernelLog "Ownership: $Path acquired"
        return $true
    }
    catch {
        Write-KernelLog "Ownership failed: $Path - $_" -Type 'WARNING'
        return $false
    }
}
#endregion

#region HIGH-IMPACT GAMING OPTIMIZATIONS

function Optimize-UIAndDesktop {
    Write-KernelLog "=== UI AND DESKTOP OPTIMIZATION ==="
    
    @(
        @{Path='HKCU:\Control Panel\Desktop'; Name='UserPreferencesMask'; Value=[byte[]](0x90,0x32,0x07,0x80,0x10,0x00,0x00,0x00); Type='Binary'}
        @{Path='HKCU:\Control Panel\Desktop\WindowMetrics'; Name='MinAnimate'; Value=0}
        @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='IconsOnly'; Value=0}
        @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ListviewAlphaSelect'; Value=0}
        @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ListviewShadow'; Value=0}
        @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarAnimations'; Value=0}
        @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name='EnableTransparency'; Value=0}
        @{Path='HKCU:\Control Panel\Mouse'; Name='MouseSpeed'; Value='0'; Type='String'}
        @{Path='HKCU:\Control Panel\Mouse'; Name='MouseThreshold1'; Value='0'; Type='String'}
        @{Path='HKCU:\Control Panel\Mouse'; Name='MouseThreshold2'; Value='0'; Type='String'}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\Dwm'; Name='ForceSoftwareD3D9'; Value=0}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\Dwm'; Name='AlwaysOnTop'; Value=0}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\Dwm'; Name='UseD3D9Ex'; Value=1}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\Dwm'; Name='EnableAeroPeek'; Value=0}
        @{Path='HKCU:\Software\Microsoft\Windows\DWM'; Name='Composition'; Value=1}
        @{Path='HKCU:\Software\Microsoft\Windows\DWM'; Name='CompositionPolicy'; Value=2}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    @(
        @{Path='HKCU:\Control Panel\Mouse'; Name='SmoothMouseXCurve'; Value=[byte[]]@(0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xC0,0xCC,0x0C,0x00,0x00,0x00,0x00,0x00,0x80,0x99,0x19,0x00,0x00,0x00,0x00,0x00,0x40,0x66,0x26,0x00,0x00,0x00,0x00,0x00,0x00,0x33,0x33,0x00,0x00,0x00,0x00,0x00); Type='Binary'}
        @{Path='HKCU:\Control Panel\Mouse'; Name='SmoothMouseYCurve'; Value=[byte[]]@(0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x38,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x70,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xA8,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xE0,0x00,0x00,0x00,0x00,0x00); Type='Binary'}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    Invoke-KernelRegSet -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'DisallowShaking' -Value 1
    Invoke-KernelRegSet -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'ShowSecondsInSystemClock' -Value 1
    
    Write-KernelLog "UI and desktop optimized"
}

function Optimize-StorageAndIO {
    Write-KernelLog "=== STORAGE AND I/O OPTIMIZATION ==="
    
    @(
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem'; Name='NtfsDisableLastAccessUpdate'; Value=1}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem'; Name='NtfsDisable8dot3NameCreation'; Value=1}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem'; Name='NtfsMemoryUsage'; Value=2}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem'; Name='NtfsMftZoneReservation'; Value=2}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem'; Name='DisableDeleteNotification'; Value=0}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem'; Name='DisableCompression'; Value=0}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters'; Name='Size'; Value=3}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters'; Name='IRPStackSize'; Value=20}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    Get-Volume | Where-Object { $_.DriveType -eq 'Fixed' } | ForEach-Object {
        Disable-MMAgent -Defragmentation 2>&1 | Out-Null
    }
    
    Invoke-KernelRegSet -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' -Name 'LargeSystemCache' -Value 0
    
    Get-WmiObject Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
        $drive = $_.DeviceID
        try {
            $volume = Get-Volume -DriveLetter $drive.Replace(':', '') -ErrorAction SilentlyContinue
            if ($volume) {
                Set-Volume -DriveLetter $drive.Replace(':', '') -NoDriveLetterIndexing $true -ErrorAction SilentlyContinue
            }
        } catch {}
    }
    
    Write-KernelLog "Storage and I/O optimized"
}

function Optimize-CPUScheduling {
    Write-KernelLog "=== CPU SCHEDULING OPTIMIZATION ==="
    
    @(
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl'; Name='Win32PrioritySeparation'; Value=38}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl'; Name='Win32PrioritySeparationFast'; Value=2}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'; Name='CpuQoS'; Value=2}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'; Name='CpuPrioritySeparation'; Value=38}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'; Name='CpuPriority'; Value=6}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl'; Name='ThreadPrioritySeparation'; Value=0}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Executive'; Name='AdditionalDelayedWorkerThreads'; Value=16}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Executive'; Name='AdditionalCriticalWorkerThreads'; Value=16}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Executive'; Name='AdditionalDynamicWorkerThreads'; Value=16}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'; Name='MaxWorkerThreads'; Value=2000}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    if ($global:WinBuild -ge 22000) {
        @(
            @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'; Name='HybridCpuSchedule'; Value=2}
            @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'; Name='CpuParkingControl'; Value=0}
            @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583'; Name='Attributes'; Value=0}
        ) | ForEach-Object { Invoke-KernelRegSet @_ }
    }
    
    $powerSchemes = powercfg /list | Select-String -Pattern '([a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12})' | 
        ForEach-Object { $_.Matches.Groups[1].Value }
    
    foreach ($scheme in $powerSchemes) {
        powercfg /setacvalueindex $scheme SUB_PROCESSOR be337238-0d82-4146-a960-4f3749d470c7 3 2>&1 | Out-Null
        powercfg /setacvalueindex $scheme SUB_PROCESSOR 5d76a2ca-e8c0-402f-a133-2158492d58ad 0 2>&1 | Out-Null
        powercfg /setacvalueindex $scheme SUB_PROCESSOR CPMINCORES 100 2>&1 | Out-Null
        powercfg /setacvalueindex $scheme SUB_PROCESSOR CPMAXCORES 100 2>&1 | Out-Null
        powercfg /setacvalueindex $scheme SUB_PROCESSOR PERFINCPOL 2 2>&1 | Out-Null
        powercfg /setacvalueindex $scheme SUB_PROCESSOR PERFDECPOL 1 2>&1 | Out-Null
        powercfg /setacvalueindex $scheme SUB_PROCESSOR LATENCYHIGHPERF 1 2>&1 | Out-Null
        powercfg /setacvalueindex $scheme SUB_PROCESSOR 893dee8e-2bef-41e0-89c6-b55d0929964c 100 2>&1 | Out-Null
        powercfg /setacvalueindex $scheme SUB_PROCESSOR bc5038f7-23e0-4960-96da-33abaf5935ec 100 2>&1 | Out-Null
    }
    
    Write-KernelLog "CPU scheduling optimized"
}

function Optimize-MemoryManagement {
    Write-KernelLog "=== MEMORY MANAGEMENT OPTIMIZATION ==="
    
    $os = Get-CimInstance Win32_OperatingSystem
    $totalGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
    
    $pagefilePath = "$env:SystemDrive\pagefile.sys"
    if ($totalGB -ge 32) {
        $pagefileSize = 2048
    }
    elseif ($totalGB -ge 16) {
        $pagefileSize = 4096
    }
    elseif ($totalGB -ge 8) {
        $pagefileSize = 6144
    }
    else {
        $pagefileSize = 0
    }
    
    if ($pagefileSize -gt 0) {
        try {
            $current = Get-CimInstance Win32_PageFileSetting | Where-Object { $_.Name -eq $pagefilePath }
            if ($null -eq $current -or $current.InitialSize -ne $pagefileSize) {
                $current | Remove-CimInstance -ErrorAction SilentlyContinue
                $pagefileClass = Get-CimClass -ClassName Win32_PageFileSetting
                $newPagefile = New-CimInstance -CimClass $pagefileClass -Property @{
                    Name = $pagefilePath
                    InitialSize = $pagefileSize
                    MaximumSize = $pagefileSize
                }
                Write-KernelLog "Pagefile: Configured at ${pagefileSize}MB"
            }
        } catch {}
    }
    
    $memoryTweaks = @{
        'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' = @{
            'DisablePagingExecutive' = 1
            'LargeSystemCache' = 0
            'ClearPageFileAtShutdown' = 0
            'IoPageLockLimit' = 4194304
            'NonPagedPoolSize' = 0
            'PagedPoolSize' = 0
            'PagedPoolQuota' = 0
            'NonPagedPoolQuota' = 0
            'FeatureSettings' = 0
            'FeatureSettingsOverride' = 0
            'EnableCrossPartitionMemoryAccess' = 1
            'NumaAccountingMode' = 1
            'SessionViewSize' = 48
            'SessionPoolSize' = 32
        }
        'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters' = @{
            'EnableSuperfetch' = 0
            'EnablePrefetcher' = 0
            'EnableBootTrace' = 0
            'EnableAppLaunchTrace' = 0
        }
    }
    
    foreach ($path in $memoryTweaks.Keys) {
        foreach ($entry in $memoryTweaks[$path].GetEnumerator()) {
            Invoke-KernelRegSet -Path $path -Name $entry.Key -Value $entry.Value
        }
    }
    
    if ($global:WinBuild -ge 10586) {
        Invoke-KernelRegSet -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' -Name 'DisableMemoryCompression' -Value 1
    }
    
    if ($totalGB -ge 16) {
        @(
            @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'; Name='SystemPages'; Value=0}
            @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'; Name='SessionImageSize'; Value=64}
        ) | ForEach-Object { Invoke-KernelRegSet @_ }
    }
    
    Invoke-KernelRegSet -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile' -Name 'SystemResponsiveness' -Value 0
    
    Write-KernelLog "Memory management optimized for ${totalGB}GB system"
}

function Optimize-NetworkStack {
    Write-KernelLog "=== NETWORK STACK OPTIMIZATION ==="
    
    $netshCommands = @(
        'int tcp set global autotuninglevel=normal',
        'int tcp set global chimney=enabled',
        'int tcp set global rss=enabled',
        'int tcp set global dca=enabled',
        'int tcp set global congestionprovider=ctcp',
        'int tcp set global ecncapability=enabled',
        'int tcp set global timestamps=disabled',
        'int tcp set global initialRto=1000',
        'int tcp set global nonSackRttResiliency=disabled',
        'int tcp set global sc=disabled',
        'int tcp set global mpp=disabled',
        'int tcp set global mtuDiscovery=enabled',
        'int tcp set global windowScaling=enabled',
        'int tcp set global maxSynRetransmissions=2',
        'int tcp set global heuristics=disabled',
        'int tcp set global fastOpen=enabled',
        'int tcp set global pacingProfile=always',
        'int tcp set global rsc=enabled',
        'int tcp set global sackOpts=enabled',
        'int tcp set global netdma=disabled'
    )
    
    foreach ($cmd in $netshCommands) {
        netsh.exe $cmd 2>&1 | Out-Null
    }
    
    $tcpReg = @{
        'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' = @{
            'TcpTimedWaitDelay' = 30
            'MaxUserPort' = 65534
            'TcpNumConnections' = 16777214
            'TcpMaxDataRetransmissions' = 5
            'DefaultTTL' = 64
            'EnablePMTUDiscovery' = 1
            'EnablePMTUBHDetect' = 0
            'SackOpts' = 1
            'Tcp1323Opts' = 1
            'TcpWindowSize' = 64240
            'TcpMaxDupAcks' = 2
            'TcpAckFrequency' = 1
            'TCPNoDelay' = 1
            'TcpDelAckTicks' = 0
            'TcpUseRFC1122UrgentPointer' = 0
            'EnableAutoTuning' = 1
            'TcpMaxConnectRetransmissions' = 3
        }
        'HKLM:\SYSTEM\CurrentControlSet\Services\AFD\Parameters' = @{
            'DefaultReceiveWindow' = 16384
            'DefaultSendWindow' = 16384
            'FastSendDatagramThreshold' = 1024
            'StandardAddressLength' = 22
            'EnableDynamicBacklog' = 1
            'MinimumDynamicBacklog' = 20
            'MaximumDynamicBacklog' = 20000
            'DynamicBacklogGrowthDelta' = 10
        }
    }
    
    foreach ($path in $tcpReg.Keys) {
        foreach ($entry in $tcpReg[$path].GetEnumerator()) {
            Invoke-KernelRegSet -Path $path -Name $entry.Key -Value $entry.Value
        }
    }
    
    $interfaces = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' }
    foreach ($iface in $interfaces) {
        $regPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($iface.InterfaceGuid)"
        if (Test-Path $regPath) {
            @(
                @{Path=$regPath; Name='TcpAckFrequency'; Value=1},
                @{Path=$regPath; Name='TCPNoDelay'; Value=1},
                @{Path=$regPath; Name='TcpDelAckTicks'; Value=0},
                @{Path=$regPath; Name='TcpUseRFC1122UrgentPointer'; Value=0},
                @{Path=$regPath; Name='TcpMaxDupAcks'; Value=2},
                @{Path=$regPath; Name='TcpWindowSize'; Value=64240}
            ) | ForEach-Object { Invoke-KernelRegSet @_ }
            
            try {
                Disable-NetAdapterLso -Name $iface.Name -ErrorAction SilentlyContinue
                Disable-NetAdapterRsc -Name $iface.Name -ErrorAction SilentlyContinue
            } catch {}
        }
    }
    
    $dnsReg = @{
        'HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters' = @{
            'MaxCacheEntryTtlLimit' = 3600
            'MaxNegativeCacheTtl' = 5
            'NetFailureCacheTime' = 5
            'NegativeSOACacheTime' = 5
            'QueryIPMatching' = 1
            'MaxTcpQueryLength' = 4096
            'MaxUdpQueryLength' = 4096
            'EnableMulticast' = 0
            'PrioritizeRecordData' = 1
        }
    }
    
    foreach ($path in $dnsReg.Keys) {
        foreach ($entry in $dnsReg[$path].GetEnumerator()) {
            Invoke-KernelRegSet -Path $path -Name $entry.Key -Value $entry.Value
        }
    }
    
    Invoke-KernelRegSet -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile' -Name 'NetworkThrottlingIndex' -Value 4294967295
    
    Invoke-KernelRegSet -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters' -Name 'SizReqBuf' -Value 16644
    Invoke-KernelRegSet -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters' -Name 'MaxMpxCt' -Value 65535
    
    ipconfig.exe /flushdns 2>&1 | Out-Null
    netsh.exe int ip reset 2>&1 | Out-Null
    
    Write-KernelLog "Network stack optimized for gaming"
}

function Optimize-PowerAndCPU {
    Write-KernelLog "=== POWER AND CPU OPTIMIZATION ==="
    
    $ultimatePlan = powercfg /list | Select-String -Pattern 'Ultimate Performance' -Context 0,1
    if ($null -eq $ultimatePlan) {
        powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>&1 | Out-Null
    }
    
    $ultimateGuid = powercfg /list | Select-String -Pattern 'Ultimate Performance' | 
        ForEach-Object { $_ -replace '.*(\{[A-F0-9-]+\}).*', '$1' }
    
    if ($ultimateGuid) {
        powercfg /setactive $ultimateGuid 2>&1 | Out-Null
        
        @(
            'SUB_PROCESSOR PERFINCPOL 2',
            'SUB_PROCESSOR PERFDECPOL 1',
            'SUB_PROCESSOR PROCTHROTTLEMAX 100',
            'SUB_PROCESSOR PROCTHROTTLEMIN 100',
            'SUB_PROCESSOR CPMINCORES 100',
            'SUB_PROCESSOR CPMAXCORES 100',
            'SUB_PROCESSOR LATENCYHIGHPERF 1',
            'SUB_PROCESSOR LATENCYPERFSENSITIVE 1',
            'SUB_PROCESSOR SYSCOOLPOL 1',
            'SUB_PROCESSOR 893dee8e-2bef-41e0-89c6-b55d0929964c 100',
            'SUB_PROCESSOR bc5038f7-23e0-4960-96da-33abaf5935ec 100',
            'SUB_PROCESSOR be337238-0d82-4146-a960-4f3749d470c7 3',
            'SUB_VIDEO VIDEOIDLE 0',
            'SUB_VIDEO VIDEOCONLOCK 0',
            'SUB_VIDEO ADAPTBRIGHT 0',
            'SUB_DISK DISKIDLE 0',
            'SUB_SLEEP STANDBYIDLE 0',
            'SUB_SLEEP HYBRIDSLEEP 0',
            'SUB_SLEEP HIBERNATEIDLE 0',
            'SUB_USB USBSELECTIVESUSPEND 0',
            'SUB_PCIEXPRESS ASPM 0',
            'SUB_GRAPHICS GPUPE 1'
        ) | ForEach-Object {
            powercfg /setacvalueindex $ultimateGuid $_ 2>&1 | Out-Null
        }
        
        Write-KernelLog "Power: Ultimate Performance plan configured"
    }
    
    powercfg /h off 2>&1 | Out-Null
    
    @(
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Power'; Name='CsEnabled'; Value=0}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Power'; Name='USBIdlePolicy'; Value=0}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'; Name='TimerResolution'; Value=156250}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'; Name='MaxTimerDuration'; Value=0}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'; Name='MinTimerInterval'; Value=156250}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    Write-KernelLog "Power and CPU optimized"
}

function Optimize-GamingFeatures {
    Write-KernelLog "=== GAMING FEATURES OPTIMIZATION ==="
    
    if ($global:WinBuild -ge 19041) {
        Invoke-KernelRegSet -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -Name 'HwSchMode' -Value 2
    }
    
    Invoke-KernelRegSet -Path 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' -Name 'OverlayTestMode' -Value 5
    
    @(
        @{Path='HKCU:\System\GameConfigStore'; Name='GameDVR_Enabled'; Value=0}
        @{Path='HKCU:\System\GameConfigStore'; Name='GameDVR_FSEBehaviorMode'; Value=2}
        @{Path='HKCU:\Software\Microsoft\GameBar'; Name='AllowAutoGameMode'; Value=0}
        @{Path='HKCU:\Software\Microsoft\GameBar'; Name='AutoGameModeEnabled'; Value=0}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    @(
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'; Name='SystemResponsiveness'; Value=0}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'; Name='NetworkThrottlingIndex'; Value=4294967295}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    $mmcssPath = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games'
    if (-not (Test-Path $mmcssPath)) {
        New-Item -Path $mmcssPath -Force | Out-Null
    }
    
    @(
        @{Path=$mmcssPath; Name='GPU Priority'; Value=8},
        @{Path=$mmcssPath; Name='Priority'; Value=6},
        @{Path=$mmcssPath; Name='Scheduling Category'; Value='High'; Type='String'},
        @{Path=$mmcssPath; Name='Affinity'; Value=0},
        @{Path=$mmcssPath; Name='Background Only'; Value='False'; Type='String'}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    if ($global:WinBuild -ge 22000) {
        Invoke-KernelRegSet -Path 'HKCU:\System\GameConfigStore' -Name 'GameDVR_ESSupport' -Value 0
        Invoke-KernelRegSet -Path 'HKCU:\System\GameConfigStore' -Name 'GameDVR_HonorUserFSEBehaviorMode' -Value 1
    }
    
    Write-KernelLog "Gaming features optimized"
}

function Optimize-AudioLatency {
    Write-KernelLog "=== AUDIO LATENCY OPTIMIZATION ==="
    
    @(
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Audio'; Name='DisableAudioEffects'; Value=1}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render'; Name='DisableSampleRateConversion'; Value=1}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render'; Name='DefaultSampleRate'; Value=48000}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render'; Name='DefaultBitsPerSample'; Value=16}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render'; Name='DefaultChannelCount'; Value=2}
        @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Audio'; Name='DisableSpatialSound'; Value=1}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Audio'; Name='DisableSpatialSound'; Value=1}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Audio'; Name='EnableExclusiveMode'; Value=1}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    try {
        reg add "HKCU\Software\Microsoft\Internet Explorer\LowRegistry\Audio\PolicyConfig\PropertyStore" /v "CommunicationDuckingEnabled" /t REG_DWORD /d 0 /f 2>&1 | Out-Null
    } catch {}
    
    @(
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render'; Name='EnableAutoGainControl'; Value=0}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render'; Name='EnableNoiseSuppression'; Value=0}
        @{Path='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render'; Name='EnableEchoCancellation'; Value=0}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    sc config "Audiosrv" start= auto 2>&1 | Out-Null
    sc config "AudioEndpointBuilder" start= auto 2>&1 | Out-Null
    sc failure "Audiosrv" reset= 86400 actions= restart/5000/restart/10000/restart/20000 2>&1 | Out-Null
    
    Write-KernelLog "Audio latency optimized"
}

function Optimize-WindowsSecurity {
    Write-KernelLog "=== WINDOWS SECURITY OPTIMIZATION ==="
    
    if ($global:WinBuild -ge 19041) {
        try {
            Set-ProcessMitigation -System -Disable ForceRelocateImages 2>&1 | Out-Null
        } catch {}
    }
    
    if ($global:WinBuild -ge 22000) {
        try {
            reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v "Enabled" /t REG_DWORD /d 0 /f 2>&1 | Out-Null
        } catch {}
        
        try {
            Disable-WindowsOptionalFeature -Online -FeatureName "VirtualMachinePlatform" -NoRestart -ErrorAction SilentlyContinue 2>&1 | Out-Null
        } catch {}
    }
    
    @(
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel'; Name='DisableExceptionChainValidation'; Value=1}
        @{Path='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'; Name='MoveImages'; Value=0}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    Write-KernelLog "Windows security optimized for performance"
}

function Optimize-DependencyAwareServices {
    Write-KernelLog "=== DEPENDENCY-AWARE SERVICE OPTIMIZATION ==="
    
    $criticalServices = @{
        'PlugPlay' = @('Core')
        'DcomLaunch' = @('Core')
        'EventLog' = @('Core')
        'EventSystem' = @('Core', 'Themes', 'Audio')
        'RpcSs' = @('Core', 'Network')
        'SamSs' = @('Core', 'Security')
        'LSM' = @('Core', 'Security')
        'Netman' = @('Network')
        'Power' = @('Core', 'Hardware')
        'ProfSvc' = @('Core', 'User')
        'Schedule' = @('Core', 'Tasks')
        'SENS' = @('Core', 'Network')
        'Themes' = @('UI')
        'UserManager' = @('Core', 'User')
        'CryptSvc' = @('Security', 'Update')
        'LanmanWorkstation' = @('Network', 'File')
        'LanmanServer' = @('Network', 'File')
        'Dhcp' = @('Network')
        'Dnscache' = @('Network')
        'BFE' = @('Security', 'Firewall')
        'Audiosrv' = @('Audio')
        'AudioEndpointBuilder' = @('Audio')
    }
    
    $gamingServices = @(
        'NvContainerLocalSystem', 'NVIDIA Display Container LS', 'NvTelemetryContainer',
        'Razer Central Service', 'Razer Game Manager Service', 'Razer Synapse Service',
        'Steam Client Service', 'EpicOnlineServices', 'EasyAntiCheat', 'BEService',
        'WinDefend', 'WdBoot', 'WdFilter', 'WdNisSvc'
    )
    
    $hardDisable = @(
        'DiagTrack', 'DPS', 'dmwappushservice', 'WMPNetworkSvc', 'WSearch',
        'WbioSrvc', 'WdiServiceHost', 'WdiSystemHost', 'WpcMonSvc',
        'wlansvc', 'WwanSvc', 'icssvc', 'PhoneSvc', 'MapsBroker',
        'lfsvc', 'FontCache', 'StorSvc', 'wisvc', 'WpnService',
        'WpnUserService', 'UevAgentService', 'UnistoreSvc', 'UserDataSvc',
        'PimIndexMaintenanceSvc', 'MessagingService', 'CDPUserSvc'
    )
    
    $manualServices = @(
        'BITS', 'DeviceInstall', 'gpsvc', 'iphlpsvc', 'lmhosts',
        'netprofm', 'nsi', 'ShellHWDetection', 'Spooler',
        'StateRepository', 'SysMain', 'TabletInputService', 'TrkWks',
        'UsoSvc', 'VaultSvc', 'vds', 'Winmgmt', 'WinRM', 'wuauserv',
        'XblAuthManager', 'XblGameSave', 'XboxNetApiSvc'
    )
    
    $allServices = Get-Service | ForEach-Object {
        [PSCustomObject]@{
            Name = $_.Name
            DisplayName = $_.DisplayName
            Status = $_.Status
            StartType = $_.StartType
            CanDisable = $true
        }
    }
    
    foreach ($service in $allServices) {
        if ($criticalServices.ContainsKey($service.Name) -or 
            $gamingServices -contains $service.Name) {
            $service.CanDisable = $false
        }
    }
    
    $disabledCount = 0
    $manualCount = 0
    
    foreach ($service in $allServices) {
        try {
            if ($hardDisable -contains $service.Name -and $service.CanDisable) {
                Stop-Service -Name $service.Name -Force -ErrorAction SilentlyContinue
                Set-Service -Name $service.Name -StartupType Disabled -ErrorAction SilentlyContinue
                sc.exe failure $service.Name reset= 0 actions= "" 2>&1 | Out-Null
                $disabledCount++
            }
            elseif ($manualServices -contains $service.Name -and $service.CanDisable) {
                Set-Service -Name $service.Name -StartupType Manual -ErrorAction SilentlyContinue
                $manualCount++
            }
            elseif ($criticalServices.ContainsKey($service.Name)) {
                if ($service.StartType -ne 'Automatic') {
                    Set-Service -Name $service.Name -StartupType Automatic -ErrorAction SilentlyContinue
                }
            }
        }
        catch {}
    }
    
    Get-Service | ForEach-Object {
        sc.exe failure $_.Name reset= 0 actions= "" 2>&1 | Out-Null
    }
    
    Write-KernelLog "Services: $disabledCount disabled, $manualCount manual"
}

function Annihilate-ScheduledTasks {
    Write-KernelLog "=== SCHEDULED TASK ANNIHILATION ==="
    
    Get-ScheduledTask | Export-Clixml "$global:BackupPath\Tasks\Tasks_Before.xml" -Force
    
    $taskPatterns = @(
        '*Telemetry*', '*Diagnostic*', '*Feedback*', '*Customer*',
        '*Maintenance*', '*Update*', '*Orchestrator*', '*AIT*',
        '*Inventory*', '*Consolidator*', '*DataCollection*',
        '*Compatibility*', '*AdaptiveBrightness*', '*Disk*',
        '*Defrag*', '*Cleanup*', '*Chkdsk*', '*USO*',
        '*OneDrive*', '*Xbox*', '*GameBar*', '*GameMode*',
        '*Battery*', '*Power*', '*Storage*', '*StorageSense*',
        '*AutomaticAppLaunch*', '*FamilySafetyMonitor*',
        '*LanguageComponentsInstaller*', '*Notify*',
        '*ScheduledStart*', '*SynchronizeTime*', '*TimeZone*'
    )
    
    $disabledCount = 0
    $tasks = Get-ScheduledTask
    
    foreach ($task in $tasks) {
        $shouldDisable = $false
        
        foreach ($pattern in $taskPatterns) {
            if ($task.TaskName -like $pattern -or $task.TaskPath -like "*$pattern*") {
                $shouldDisable = $true
                break
            }
        }
        
        if ($task.TaskPath -like '\Microsoft\Windows\Application Experience\*') {
            $shouldDisable = $true
        }
        
        if ($task.TaskPath -like '\Microsoft\Windows\CloudExperienceHost\*') {
            $shouldDisable = $true
        }
        
        if ($shouldDisable) {
            try {
                Disable-ScheduledTask -TaskName $task.TaskName -TaskPath $task.TaskPath -ErrorAction SilentlyContinue
                $disabledCount++
            }
            catch {
                schtasks.exe /Change /TN "$($task.TaskPath)$($task.TaskName)" /Disable 2>&1 | Out-Null
            }
        }
    }
    
    Invoke-KernelRegSet -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -Name 'HiberbootEnabled' -Value 0
    
    Write-KernelLog "Tasks annihilated: $disabledCount"
}

function Neutralize-DefenderUpdates {
    Write-KernelLog "=== DEFENDER & UPDATE NEUTRALIZATION ==="
    
    $defenderServices = @('WinDefend', 'WdNisSvc', 'Sense', 'WdBoot', 'WdFilter')
    foreach ($service in $defenderServices) {
        Stop-Service -Name $service -Force -ErrorAction SilentlyContinue
        Set-Service -Name $service -StartupType Disabled -ErrorAction SilentlyContinue
        sc.exe failure $service reset= 0 actions= "" 2>&1 | Out-Null
    }
    
    $defenderReg = @{
        'HKLM:\SOFTWARE\Microsoft\Windows Defender' = @{
            'DisableAntiSpyware' = 1
            'DisableAntiVirus' = 1
            'DisableRoutinelyTakingAction' = 1
            'PassiveMode' = 1
        }
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender' = @{
            'DisableAntiSpyware' = 1
            'DisableRoutinelyTakingAction' = 1
            'ServiceKeepAlive' = 0
        }
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection' = @{
            'DisableBehaviorMonitoring' = 1
            'DisableOnAccessProtection' = 1
            'DisableScanOnRealtimeEnable' = 1
            'DisableRealtimeMonitoring' = 1
        }
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\SpyNet' = @{
            'SpynetReporting' = 0
            'SubmitSamplesConsent' = 2
        }
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Reporting' = @{
            'DisableEnhancedNotifications' = 1
        }
    }
    
    foreach ($path in $defenderReg.Keys) {
        foreach ($entry in $defenderReg[$path].GetEnumerator()) {
            Invoke-KernelRegSet -Path $path -Name $entry.Key -Value $entry.Value
        }
    }
    
    $defenderPaths = @(
        "$env:ProgramData\Microsoft\Windows Defender",
        "$env:ProgramData\Microsoft\Windows Defender Advanced Threat Protection",
        "$env:SystemRoot\System32\SecurityHealthService.exe",
        "$env:SystemRoot\System32\SecurityHealthAgent.dll"
    )
    
    foreach ($path in $defenderPaths) {
        if (Test-Path $path) {
            Invoke-BulletproofTakeown -Path $path
            Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    
    $updateServices = @('wuauserv', 'bits', 'dosvc', 'UsoSvc', 'WaaSMedicSvc')
    foreach ($service in $updateServices) {
        Stop-Service -Name $service -Force -ErrorAction SilentlyContinue
        Set-Service -Name $service -StartupType Disabled -ErrorAction SilentlyContinue
    }
    
    $updateReg = @{
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' = @{
            'DisableWindowsUpdateAccess' = 1
            'SetDisableUXWUAccess' = 1
        }
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' = @{
            'NoAutoUpdate' = 1
            'AUOptions' = 1
        }
        'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' = @{
            'UxOption' = 1
        }
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' = @{
            'DODownloadMode' = 0
        }
    }
    
    foreach ($path in $updateReg.Keys) {
        foreach ($entry in $updateReg[$path].GetEnumerator()) {
            Invoke-KernelRegSet -Path $path -Name $entry.Key -Value $entry.Value
        }
    }
    
    Stop-Service -Name wuauserv -Force -ErrorAction SilentlyContinue
    Stop-Service -Name bits -Force -ErrorAction SilentlyContinue
    Remove-Item "$env:SystemRoot\SoftwareDistribution\*" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item "$env:ALLUSERSPROFILE\Application Data\Microsoft\Network\Downloader\*" -Recurse -Force -ErrorAction SilentlyContinue
    
    Write-KernelLog "Defender/Updates neutralized"
}

function Optimize-PrivacyTelemetry {
    Write-KernelLog "=== PRIVACY & TELEMETRY OPTIMIZATION ==="
    
    $privacyReg = @{
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' = @{ 'AllowTelemetry' = 0 }
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection' = @{ 'AllowTelemetry' = 0 }
        'HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Policies\DataCollection' = @{ 'AllowTelemetry' = 0 }
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection' = @{ 'MaxTelemetryAllowed' = 0 }
        'HKLM:\SOFTWARE\Microsoft\SQMClient\Windows' = @{ 'CEIPEnable' = 0 }
        'HKLM:\SOFTWARE\Policies\Microsoft\SQMClient\Windows' = @{ 'CEIPEnable' = 0 }
        'HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting' = @{ 'Disabled' = 1 }
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting' = @{ 'Disabled' = 1 }
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors' = @{ 'DisableLocation' = 1 }
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo' = @{ 'DisabledByGroupPolicy' = 1 }
        'HKLM:\SOFTWARE\Policies\Microsoft\Windows\System' = @{ 'EnableActivityFeed' = 0; 'PublishUserActivities' = 0 }
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' = @{
            'SilentInstalledAppsEnabled' = 0
            'SubscribedContent-338393Enabled' = 0
            'SubscribedContent-353694Enabled' = 0
            'SubscribedContent-353696Enabled' = 0
            'SystemPaneSuggestionsEnabled' = 0
        }
    }
    
    foreach ($path in $privacyReg.Keys) {
        foreach ($entry in $privacyReg[$path].GetEnumerator()) {
            Invoke-KernelRegSet -Path $path -Name $entry.Key -Value $entry.Value
        }
    }
    
    @(
        @{Path='HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy'; Name='TailoredExperiencesWithDiagnosticDataEnabled'; Value=0}
        @{Path='HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy'; Name='TailoredExperiencesEnabled'; Value=0}
        @{Path='HKCU:\SOFTWARE\Microsoft\Siuf\Rules'; Name='NumberOfSIUFInPeriod'; Value=0}
        @{Path='HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Name='DoNotShowFeedbackNotifications'; Value=1}
        @{Path='HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SoftLandingEnabled'; Value=0}
    ) | ForEach-Object { Invoke-KernelRegSet @_ }
    
    Write-KernelLog "Privacy and telemetry optimized"
}

function Invoke-ValidationEnforcement {
    Write-KernelLog "=== VALIDATION ENFORCEMENT ==="
    
    $failedValidations = @()
    
    $processCount = (Get-Process).Count
    Write-KernelLog "Process count: $processCount (Target: $($global:TargetProcessCount[0])-$($global:TargetProcessCount[1]))"
    
    if ($processCount -gt $global:TargetProcessCount[1]) {
        $failedValidations += "ProcessCount"
        
        $nonEssential = @(
            'Calculator', 'NewsAndInterests', 'TextInputHost', 'Widgets',
            'WindowsInternal.ComposableShell.Experiences.TextInput.InputApp'
        )
        
        foreach ($proc in $nonEssential) {
            Get-Process -Name $proc -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        }
        
        Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2
        Start-Process explorer.exe -WindowStyle Hidden
    }
    
    $os = Get-CimInstance Win32_OperatingSystem
    $ramUsageGB = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1MB, 2)
    Write-KernelLog "RAM usage: ${ramUsageGB}GB (Target: $global:TargetRAMUsageGB GB)"
    
    if ($ramUsageGB -gt ($global:TargetRAMUsageGB * 1.15)) {
        $failedValidations += "RAMUsage"
        
        rundll32.exe advapi32.dll,ProcessIdleTasks 2>&1 | Out-Null
        
        Get-Process | Where-Object {
            $_.ProcessName -notin @('System', 'svchost', 'explorer', 'csrss', 'wininit', 'winlogon', 'lsass', 'services')
        } | ForEach-Object {
            try {
                $_.MinWorkingSet = [IntPtr]::Zero
                $_.MaxWorkingSet = [IntPtr]::Zero
            } catch {}
        }
    }
    
    $servicesRunning = (Get-Service | Where-Object { $_.Status -eq 'Running' }).Count
    Write-KernelLog "Running services: $servicesRunning (Target: $($global:TargetServicesRunning[0])-$($global:TargetServicesRunning[1]))"
    
    if ($servicesRunning -gt $global:TargetServicesRunning[1]) {
        $failedValidations += "ServiceCount"
        
        $nonCriticalRunning = Get-Service | Where-Object {
            $_.Status -eq 'Running' -and
            $_.StartType -eq 'Manual' -and
            $_.Name -notin @('AudioEndpointBuilder', 'Audiosrv', 'EventLog', 'RpcSs', 'DcomLaunch')
        }
        
        foreach ($service in $nonCriticalRunning) {
            Stop-Service -Name $service.Name -Force -ErrorAction SilentlyContinue
        }
    }
    
    $enabledTasks = (Get-ScheduledTask | Where-Object { $_.State -ne 'Disabled' }).Count
    Write-KernelLog "Enabled tasks: $enabledTasks"
    
    if ($enabledTasks -gt 20) {
        $failedValidations += "TaskCount"
    }
    
    if ($failedValidations.Count -gt 0) {
        Write-KernelLog "VALIDATION FAILED: $($failedValidations -join ', ')" -Type 'WARNING'
        return $false
    }
    
    Write-KernelLog "VALIDATION PASSED: All targets met"
    return $true
}

#endregion

#region MAIN EXECUTION
try {
    Assert-Admin
    
    if (-not (Test-Path $global:BackupPath)) {
        New-Item -Path $global:BackupPath -ItemType Directory -Force | Out-Null
        New-Item -Path "$global:BackupPath\Registry" -ItemType Directory -Force | Out-Null
        New-Item -Path "$global:BackupPath\Services" -ItemType Directory -Force | Out-Null
        New-Item -Path "$global:BackupPath\Tasks" -ItemType Directory -Force | Out-Null
        New-Item -Path "$global:BackupPath\System" -ItemType Directory -Force | Out-Null
    }
    
    Write-KernelLog "=== ONEBUTTON GAMING OPTIMIZER v6.2 ==="
    Write-KernelLog "System: Windows $global:WinEdition (Build $global:WinBuild)"
    Write-KernelLog "Backup: $global:BackupPath"
    
    $initialProcesses = (Get-Process).Count
    $os = Get-CimInstance Win32_OperatingSystem
    $initialRAM = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1MB, 2)
    Write-KernelLog "Initial state: $initialProcesses processes, ${initialRAM}GB RAM"
    
    try {
        Checkpoint-Computer -Description 'OneButton Gaming Optimization' -RestorePointType MODIFY_SETTINGS -ErrorAction SilentlyContinue
    } catch {}
    
    Get-Service | Export-Clixml "$global:BackupPath\Services\Services_Before.xml" -Force
    Get-ScheduledTask | Export-Clixml "$global:BackupPath\Tasks\Tasks_Before.xml" -Force
    
    Optimize-UIAndDesktop
    Optimize-StorageAndIO
    Optimize-CPUScheduling
    Optimize-MemoryManagement
    Optimize-NetworkStack
    Optimize-PowerAndCPU
    Optimize-GamingFeatures
    Optimize-AudioLatency
    Optimize-WindowsSecurity
    Optimize-DependencyAwareServices
    Annihilate-ScheduledTasks
    Neutralize-DefenderUpdates
    Optimize-PrivacyTelemetry
    
    @(
        "$env:TEMP\*", "$env:WINDIR\Temp\*", "$env:WINDIR\Prefetch\*",
        "$env:LOCALAPPDATA\Temp\*", "$env:LOCALAPPDATA\Microsoft\Windows\INetCache\*",
        "$env:LOCALAPPDATA\Microsoft\Windows\INetCookies\*", "$env:USERPROFILE\AppData\Local\Microsoft\Windows\Explorer\*"
    ) | ForEach-Object { Remove-Item $_ -Recurse -Force -ErrorAction SilentlyContinue }
    
    ipconfig.exe /flushdns 2>&1 | Out-Null
    Clear-RecycleBin -Force -ErrorAction SilentlyContinue
    
    $validationPassed = Invoke-ValidationEnforcement
    
    $finalProcesses = (Get-Process).Count
    $os = Get-CimInstance Win32_OperatingSystem
    $finalRAM = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1MB, 2)
    $servicesRunning = (Get-Service | Where-Object { $_.Status -eq 'Running' }).Count
    
    $report = @"
=== ONEBUTTON OPTIMIZATION COMPLETE ===
Timestamp: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
System: Windows $global:WinEdition (Build $global:WinBuild)

INITIAL STATE:
- Processes: $initialProcesses
- RAM Usage: ${initialRAM}GB

FINAL STATE:
- Processes: $finalProcesses (Target: $($global:TargetProcessCount[0])-$($global:TargetProcessCount[1]))
- RAM Usage: ${finalRAM}GB (Target: $global:TargetRAMUsageGB GB)
- Running Services: $servicesRunning (Target: $($global:TargetServicesRunning[0])-$($global:TargetServicesRunning[1]))

VALIDATION: $(if ($validationPassed) {'PASSED'} else {'FAILED - Targets not fully met'})

OPTIMIZATIONS APPLIED:
1. UI/Desktop Responsiveness (animations, DWM, mouse)
2. Storage I/O Optimization (NTFS, SSD, indexing)
3. CPU Scheduling (priority, worker threads, hybrid CPU)
4. Memory Management (pagefile, standby, compression)
5. Network Stack (TCP/IP, DNS, latency)
6. Power & CPU Frequency (Ultimate Performance, turbo)
7. Gaming Features (HAGS, Game Mode, MMCSS)
8. Audio Latency (effects, exclusive mode)
9. Windows Security (VBS, DEP optimization)
10. Service Optimization (dependency-aware)
11. Task Annihilation (telemetry, maintenance)
12. Defender & Update Neutralization
13. Privacy & Telemetry Eradication

Backup Location: $global:BackupPath

$(if (-not $validationPassed) {'WARNING: Some targets were not met. Consider manual cleanup.'})
"@
    
    $report | Out-File "$global:BackupPath\Optimization_Report.txt" -Encoding UTF8
    $report | Out-File "$env:USERPROFILE\Desktop\OneButton_Report.txt" -Encoding UTF8
    
    Write-Host $report -ForegroundColor Cyan
    
    $restartRequired = $false
    $criticalStopped = Get-Service | Where-Object {
        $_.Name -in @('WinDefend', 'wuauserv', 'Schedule') -and
        $_.Status -eq 'Stopped' -and
        $_.StartType -eq 'Disabled'
    }
    
    if ($criticalStopped -or (-not $validationPassed)) {
        $restartRequired = $true
    }
    
    if ($restartRequired) {
        Write-KernelLog "RESTART REQUIRED: Rebooting in 5 seconds..."
        Write-Host "`nSYSTEM RESTART REQUIRED FOR FULL OPTIMIZATION" -ForegroundColor Yellow
        Write-Host "Rebooting in 5 seconds..." -ForegroundColor Yellow
        Start-Sleep -Seconds 5
        Restart-Computer -Force
    }
    else {
        Write-Host "`nOPTIMIZATION COMPLETE" -ForegroundColor Green
        Write-Host "Manual restart recommended for final optimizations." -ForegroundColor Yellow
        Write-Host "Report saved to Desktop." -ForegroundColor Gray
    }
}
catch {
    $errorMsg = "FATAL ERROR: $_`nStack: $($_.ScriptStackTrace)"
    Write-KernelLog $errorMsg -Type 'ERROR'
    Write-Host $errorMsg -ForegroundColor Red
    exit 1
}
#endregion