$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../Expand-Object.ps1"

$orders = @(
    [pscustomobject]@{ Lines = @([pscustomobject]@{ Id = 1 }, [pscustomobject]@{ Id = 2 }) }
    [pscustomobject]@{ Lines = $null }
    [pscustomobject]@{ Lines = [pscustomobject]@{ Id = 3; Discount = 5 } }
)

$lines = @($orders | Expand-Object -ExpandProperty Lines)
if ($lines.Count -ne 3 -or ($lines.Id -join ',') -ne '1,2,3') {
    throw 'Expected all lines in order, skipping the null value.'
}
$csv = @($lines | ConvertTo-Csv -NoTypeInformation | ConvertFrom-Csv)
if ($csv[2].Discount -ne '5' -or $null -ne $lines[0].Discount) {
    throw 'A column introduced by a later line must survive CSV export.'
}
if ($orders[0].Lines[0].PSObject.Properties['Discount']) {
    throw 'The original line was modified.'
}

$rows = @(
    [pscustomobject]@{ Detail = [pscustomobject]@{} }
    [pscustomobject]@{ Detail = [pscustomobject]@{ Value = 0 } }
)
$details = @(Expand-Object -InputObject $rows -ExpandProperty Detail)
if ($details.Count -ne 2 -or -not $details[0].PSObject.Properties['Value'] -or $details[1].Value -ne 0) {
    throw 'An empty first object must also receive properties discovered later.'
}

$map = @{ Key = 42 }
$item = [pscustomobject]@{ Detail = $map }
$result = $item | Expand-Object -ExpandProperty Detail -NoDictionary -NoFlatten
if (-not [object]::ReferenceEquals($result, $map)) {
    throw 'The dictionary and flattening switches must apply to the selected value.'
}
