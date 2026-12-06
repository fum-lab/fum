import CVulkan
import Foundation

struct ОшибкаVulkan: Error {
    let операция: String
    let код: Int32
}

private func проверить(_ код: VkResult, _ операция: String) throws {
    guard код == VK_SUCCESS else { throw ОшибкаVulkan(операция: операция, код: код.rawValue) }
}

private func сРасширением<T>(_ имя: String, _ действие: (UnsafePointer<UnsafePointer<CChar>?>) throws -> T) rethrows -> T {
    try имя.withCString { строка in
        var указатель: UnsafePointer<CChar>? = строка
        return try withUnsafePointer(to: &указатель, действие)
    }
}

final class ВычислениеVulkan {
    let экземпляр: VkInstance
    let устройство: VkDevice
    let физическое: VkPhysicalDevice
    let семейство: UInt32

    init() throws {
        var экземпляр: VkInstance?
        try сРасширением("VK_KHR_portability_enumeration") { расширение in
            var описание = VkInstanceCreateInfo()
            описание.sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO
            описание.flags = VK_INSTANCE_CREATE_ENUMERATE_PORTABILITY_BIT_KHR.rawValue
            описание.enabledExtensionCount = 1
            описание.ppEnabledExtensionNames = расширение
            try проверить(vkCreateInstance(&описание, nil, &экземпляр), "vkCreateInstance")
        }
        guard let экземпляр else { throw ОшибкаVulkan(операция: "VkInstance", код: -1) }
        var сохранитьЭкземпляр = false
        defer { if !сохранитьЭкземпляр { vkDestroyInstance(экземпляр, nil) } }

        var число: UInt32 = 0
        try проверить(vkEnumeratePhysicalDevices(экземпляр, &число, nil), "vkEnumeratePhysicalDevices")
        var устройства = [VkPhysicalDevice?](repeating: nil, count: Int(число))
        try проверить(vkEnumeratePhysicalDevices(экземпляр, &число, &устройства), "vkEnumeratePhysicalDevices")
        guard let физическое = устройства.compactMap({ $0 }).first(where: { кандидат in
            var свойства = VkPhysicalDeviceProperties()
            vkGetPhysicalDeviceProperties(кандидат, &свойства)
            return свойства.deviceType == VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU
                || свойства.deviceType == VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU
        }) else { throw ОшибкаVulkan(операция: "Физический GPU", код: -1) }

        число = 0
        vkGetPhysicalDeviceQueueFamilyProperties(физическое, &число, nil)
        var очереди = [VkQueueFamilyProperties](repeating: .init(), count: Int(число))
        vkGetPhysicalDeviceQueueFamilyProperties(физическое, &число, &очереди)
        guard let индекс = очереди.firstIndex(where: { $0.queueFlags & VK_QUEUE_COMPUTE_BIT.rawValue != 0 })
        else { throw ОшибкаVulkan(операция: "Очередь вычислений", код: -1) }
        let семейство = UInt32(индекс)
        var устройство: VkDevice?
        try сРасширением("VK_KHR_portability_subset") { расширение in
            var приоритет: Float = 1
            try withUnsafePointer(to: &приоритет) { приоритет in
                var очередь = VkDeviceQueueCreateInfo()
                очередь.sType = VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO
                очередь.queueFamilyIndex = семейство
                очередь.queueCount = 1
                очередь.pQueuePriorities = приоритет
                try withUnsafePointer(to: &очередь) { очередь in
                    var описание = VkDeviceCreateInfo()
                    описание.sType = VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO
                    описание.queueCreateInfoCount = 1
                    описание.pQueueCreateInfos = очередь
                    описание.enabledExtensionCount = 1
                    описание.ppEnabledExtensionNames = расширение
                    try проверить(vkCreateDevice(физическое, &описание, nil, &устройство), "vkCreateDevice")
                }
            }
        }
        guard let устройство else { throw ОшибкаVulkan(операция: "VkDevice", код: -1) }
        self.устройство = устройство
        self.экземпляр = экземпляр
        self.физическое = физическое
        self.семейство = семейство
        сохранитьЭкземпляр = true
    }

    deinit {
        vkDestroyDevice(устройство, nil)
        vkDestroyInstance(экземпляр, nil)
    }

    func загрузить(_ слова: [UInt32]) throws -> VkShaderModule {
        guard слова.first == 0x07230203 else { throw ОшибкаVulkan(операция: "Заголовок SPIR-V", код: -1) }
        var модуль: VkShaderModule?
        try слова.withUnsafeBufferPointer { данные in
            var описание = VkShaderModuleCreateInfo()
            описание.sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO
            описание.codeSize = данные.count * MemoryLayout<UInt32>.stride
            описание.pCode = данные.baseAddress
            try проверить(vkCreateShaderModule(устройство, &описание, nil, &модуль), "vkCreateShaderModule")
        }
        guard let модуль else { throw ОшибкаVulkan(операция: "VkShaderModule", код: -1) }
        return модуль
    }
}

extension ВычислениеVulkan {
    func выполнить(_ модуль: VkShaderModule, вход: UInt32) throws -> UInt32 {
        var описаниеБуфера = VkBufferCreateInfo()
        описаниеБуфера.sType = VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO
        описаниеБуфера.size = 4
        описаниеБуфера.usage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT.rawValue
        var буфер: VkBuffer?
        try проверить(vkCreateBuffer(устройство, &описаниеБуфера, nil, &буфер), "vkCreateBuffer")
        var память: VkDeviceMemory?
        defer {
            vkDestroyBuffer(устройство, буфер, nil)
            vkFreeMemory(устройство, память, nil)
        }
        var требования = VkMemoryRequirements()
        vkGetBufferMemoryRequirements(устройство, буфер, &требования)
        var свойства = VkPhysicalDeviceMemoryProperties()
        vkGetPhysicalDeviceMemoryProperties(физическое, &свойства)
        let доступ = VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT.rawValue | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT.rawValue
        let тип = withUnsafeBytes(of: &свойства.memoryTypes) { байты in
            let типы = байты.bindMemory(to: VkMemoryType.self)
            return (0..<Int(свойства.memoryTypeCount)).first { индекс in
                требования.memoryTypeBits & (1 << индекс) != 0 && типы[индекс].propertyFlags & доступ == доступ
            }
        }
        guard let тип else { throw ОшибкаVulkan(операция: "Память общего доступа", код: -1) }
        var размещение = VkMemoryAllocateInfo()
        размещение.sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO
        размещение.allocationSize = требования.size
        размещение.memoryTypeIndex = UInt32(тип)
        try проверить(vkAllocateMemory(устройство, &размещение, nil, &память), "vkAllocateMemory")
        try проверить(vkBindBufferMemory(устройство, буфер, память, 0), "vkBindBufferMemory")

        var привязка = VkDescriptorSetLayoutBinding()
        привязка.descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER
        привязка.descriptorCount = 1
        привязка.stageFlags = VK_SHADER_STAGE_COMPUTE_BIT.rawValue
        var схемаБуфера: VkDescriptorSetLayout?
        try withUnsafePointer(to: &привязка) { привязка in
            var описание = VkDescriptorSetLayoutCreateInfo()
            описание.sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO
            описание.bindingCount = 1
            описание.pBindings = привязка
            try проверить(vkCreateDescriptorSetLayout(устройство, &описание, nil, &схемаБуфера), "vkCreateDescriptorSetLayout")
        }
        defer { vkDestroyDescriptorSetLayout(устройство, схемаБуфера, nil) }

        var размерПула = VkDescriptorPoolSize(type: VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, descriptorCount: 1)
        var пул: VkDescriptorPool?
        try withUnsafePointer(to: &размерПула) { размерПула in
            var описание = VkDescriptorPoolCreateInfo()
            описание.sType = VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO
            описание.maxSets = 1
            описание.poolSizeCount = 1
            описание.pPoolSizes = размерПула
            try проверить(vkCreateDescriptorPool(устройство, &описание, nil, &пул), "vkCreateDescriptorPool")
        }
        defer { vkDestroyDescriptorPool(устройство, пул, nil) }
        var набор: VkDescriptorSet?
        var схемаКонвейера: VkPipelineLayout?
        try withUnsafePointer(to: &схемаБуфера) { схема in
            var описание = VkDescriptorSetAllocateInfo()
            описание.sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO
            описание.descriptorPool = пул
            описание.descriptorSetCount = 1
            описание.pSetLayouts = схема
            try проверить(vkAllocateDescriptorSets(устройство, &описание, &набор), "vkAllocateDescriptorSets")
            var вход = VkPushConstantRange(stageFlags: VK_SHADER_STAGE_COMPUTE_BIT.rawValue, offset: 0, size: 4)
            try withUnsafePointer(to: &вход) { вход in
                var описание = VkPipelineLayoutCreateInfo()
                описание.sType = VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO
                описание.setLayoutCount = 1
                описание.pSetLayouts = схема
                описание.pushConstantRangeCount = 1
                описание.pPushConstantRanges = вход
                try проверить(vkCreatePipelineLayout(устройство, &описание, nil, &схемаКонвейера), "vkCreatePipelineLayout")
            }
        }
        defer { vkDestroyPipelineLayout(устройство, схемаКонвейера, nil) }
        var диапазон = VkDescriptorBufferInfo(buffer: буфер, offset: 0, range: 4)
        withUnsafePointer(to: &диапазон) { диапазон in
            var запись = VkWriteDescriptorSet()
            запись.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET
            запись.dstSet = набор
            запись.descriptorCount = 1
            запись.descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER
            запись.pBufferInfo = диапазон
            vkUpdateDescriptorSets(устройство, 1, &запись, 0, nil)
        }
        var конвейер: VkPipeline?
        try "main".withCString { имя in
            var описание = VkComputePipelineCreateInfo()
            описание.sType = VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO
            описание.layout = схемаКонвейера
            описание.stage.sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO
            описание.stage.stage = VK_SHADER_STAGE_COMPUTE_BIT
            описание.stage.module = модуль
            описание.stage.pName = имя
            try проверить(vkCreateComputePipelines(устройство, nil, 1, &описание, nil, &конвейер), "vkCreateComputePipelines")
        }
        defer { vkDestroyPipeline(устройство, конвейер, nil) }
        var описаниеКоманд = VkCommandPoolCreateInfo()
        описаниеКоманд.sType = VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO
        описаниеКоманд.queueFamilyIndex = семейство
        var команды: VkCommandPool?
        try проверить(vkCreateCommandPool(устройство, &описаниеКоманд, nil, &команды), "vkCreateCommandPool")
        defer { vkDestroyCommandPool(устройство, команды, nil) }
        var описаниеКоманды = VkCommandBufferAllocateInfo()
        описаниеКоманды.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO
        описаниеКоманды.commandPool = команды
        описаниеКоманды.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY
        описаниеКоманды.commandBufferCount = 1
        var команда: VkCommandBuffer?
        try проверить(vkAllocateCommandBuffers(устройство, &описаниеКоманды, &команда), "vkAllocateCommandBuffers")
        var начало = VkCommandBufferBeginInfo()
        начало.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO
        try проверить(vkBeginCommandBuffer(команда, &начало), "vkBeginCommandBuffer")
        vkCmdBindPipeline(команда, VK_PIPELINE_BIND_POINT_COMPUTE, конвейер)
        vkCmdBindDescriptorSets(команда, VK_PIPELINE_BIND_POINT_COMPUTE, схемаКонвейера, 0, 1, &набор, 0, nil)
        var вход = вход
        vkCmdPushConstants(команда, схемаКонвейера, VK_SHADER_STAGE_COMPUTE_BIT.rawValue, 0, 4, &вход)
        vkCmdDispatch(команда, 1, 1, 1)
        var барьер = VkMemoryBarrier()
        барьер.sType = VK_STRUCTURE_TYPE_MEMORY_BARRIER
        барьер.srcAccessMask = VK_ACCESS_SHADER_WRITE_BIT.rawValue
        барьер.dstAccessMask = VK_ACCESS_HOST_READ_BIT.rawValue
        vkCmdPipelineBarrier(команда, VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT.rawValue,
            VK_PIPELINE_STAGE_HOST_BIT.rawValue, 0, 1, &барьер, 0, nil, 0, nil)
        try проверить(vkEndCommandBuffer(команда), "vkEndCommandBuffer")
        var очередь: VkQueue?
        vkGetDeviceQueue(устройство, семейство, 0, &очередь)
        try withUnsafePointer(to: &команда) { команда in
            var запрос = VkSubmitInfo()
            запрос.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO
            запрос.commandBufferCount = 1
            запрос.pCommandBuffers = команда
            try проверить(vkQueueSubmit(очередь, 1, &запрос, nil), "vkQueueSubmit")
        }
        try проверить(vkQueueWaitIdle(очередь), "vkQueueWaitIdle")
        var байты: UnsafeMutableRawPointer?
        try проверить(vkMapMemory(устройство, память, 0, 4, 0, &байты), "vkMapMemory")
        defer { vkUnmapMemory(устройство, память) }
        guard let байты else { throw ОшибкаVulkan(операция: "Результат GPU", код: -1) }
        return байты.load(as: UInt32.self)
    }

    func закрыть(_ модуль: VkShaderModule) {
        vkDestroyShaderModule(устройство, модуль, nil)
    }
}
