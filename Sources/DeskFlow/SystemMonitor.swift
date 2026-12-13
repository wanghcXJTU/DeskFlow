import Darwin
import Foundation
import IOKit.ps

/// 原生 macOS 轻量系统指标采集（CPU / 内存 / 电池）
final class SystemMonitor {
    private var prevCPUInfo: host_cpu_load_info?

    func sample() -> SystemMetrics {
        let cpu = readCPUUsage()
        let (memRatio, memUsedGB, memTotalGB) = readMemoryUsage()
        let (battery, charging) = readBatteryStatus()
        return SystemMetrics(
            cpuUsage: cpu,
            memoryUsage: memRatio,
            memoryUsedGB: memUsedGB,
            memoryTotalGB: memTotalGB,
            batteryLevel: battery,
            isCharging: charging
        )
    }

    private func readCPUUsage() -> Double {
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info_data_t>.stride / MemoryLayout<integer_t>.stride)
        var info = host_cpu_load_info()
        let result = withUnsafeMutablePointer(to: &info) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { intPtr in
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, intPtr, &count)
            }
        }
        guard result == KERN_SUCCESS else { return 0 }

        defer { prevCPUInfo = info }
        guard let prev = prevCPUInfo else { return 0.12 }

        let userDiff = Double(info.cpu_ticks.0 - prev.cpu_ticks.0)
        let sysDiff = Double(info.cpu_ticks.1 - prev.cpu_ticks.1)
        let idleDiff = Double(info.cpu_ticks.2 - prev.cpu_ticks.2)
        let niceDiff = Double(info.cpu_ticks.3 - prev.cpu_ticks.3)
        let total = userDiff + sysDiff + idleDiff + niceDiff
        guard total > 0 else { return 0 }
        return min(1.0, max(0.0, (userDiff + sysDiff + niceDiff) / total))
    }

    private func readMemoryUsage() -> (Double, Double, Double) {
        let totalBytes = Double(ProcessInfo.processInfo.physicalMemory)
        let totalGB = totalBytes / 1_073_741_824.0

        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.stride / MemoryLayout<integer_t>.stride)
        var vmStats = vm_statistics64()
        let result = withUnsafeMutablePointer(to: &vmStats) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { intPtr in
                host_statistics64(mach_host_self(), HOST_VM_INFO64, intPtr, &count)
            }
        }
        guard result == KERN_SUCCESS else {
            return (0, 0, totalGB)
        }

        let pageSize = Double(vm_kernel_page_size)
        let active = Double(vmStats.active_count) * pageSize
        let wired = Double(vmStats.wire_count) * pageSize
        let compressed = Double(vmStats.compressor_page_count) * pageSize
        let usedBytes = active + wired + compressed
        let usedGB = usedBytes / 1_073_741_824.0
        let ratio = min(1.0, max(0.0, usedBytes / totalBytes))
        return (ratio, usedGB, totalGB)
    }

    private func readBatteryStatus() -> (Int?, Bool) {
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef] else {
            return (nil, false)
        }

        for ps in sources {
            guard let info = IOPSGetPowerSourceDescription(snapshot, ps)?.takeUnretainedValue() as? [String: Any] else {
                continue
            }
            if let capacity = info[kIOPSCurrentCapacityKey as String] as? Int {
                let state = info[kIOPSPowerSourceStateKey as String] as? String
                let isCharging = (info[kIOPSIsChargingKey as String] as? Bool) ?? (state == kIOPSACPowerValue as String)
                return (capacity, isCharging)
            }
        }
        return (nil, false)
    }
}
