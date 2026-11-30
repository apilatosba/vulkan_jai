#import "osor_vulkan";
#import "Basic";
#import "glfw";
#import "Math";
#import "Hash_Table";
#import "Queue";
Thread :: #import "Thread";
#import "System";
ApilaDispatch :: #import "ApilaDispatch";
#import "File";

#if OS == .LINUX {
   #import "POSIX";
}

#scope_file
// i couldn get bindings generator to generate bindings for this function (you need to include vulkan headers and bla bla)
// so i manually add it here
libglfw :: #library "../glfw/linux/libglfw";
glfwCreateWindowSurface :: (instance: VkInstance, window: *GLFWwindow, allocator: *VkAllocationCallbacks, surface: *VkSurfaceKHR) -> VkResult #foreign libglfw;
#scope_export

// not all fields has to be filled for each image
// image on gpu
Image :: struct {
   image:         VkImage;
   view:          VkImageView;   // this image view is the view over the entire image.
                                 // if i need views over individual mip levels for filling the mipmaps
                                 // should i just generate the views on the fly and then destory them.
                                 // idk man. stupid vulkan api. why do we need to create this object but just passing the data as is
                                 // not enough. i have this image view here because for example in swapchain images i need this every frame
                                 //
                                 // view is only needed for attachments, i think. it is not needed in the descriptor heap
                                 //       - apila, 24/03/26
   description:   ImageDescription;
   memory:        u64;
   debugName:     string;

   #overlay(description.width)   width:   type_of(description.width);
   #overlay(description.height)  height:  type_of(description.height);
   #overlay(description.depth)   depth:   type_of(description.depth);
}

ImageDescription :: struct {
   size:          [3] u32;
   format:        VkFormat;
   arrayLayers:   u32;
   mipLevels:     u32;
   sampleCount:   u32;
   usage:         VkImageUsageFlags;

   #overlay(size[0]) width:   type_of(size[0]);
   #overlay(size[1]) height:  type_of(size[1]);
   #overlay(size[2]) depth:   type_of(size[2]);
}

// this struct is a lil big in size
// almost 1KB
Input :: struct {
   keyboard:            KeyboardState;
   mouse:               MouseState;
   polledEventsQueue:   Queue(PolledEvent);
}

KeyboardState :: struct {
   keysDown:         [MAX_KEY_COUNT] bool;
   pressedKeys:      [MAX_KEY_COUNT] u8;
   releasedKeys:     [MAX_KEY_COUNT] u8;

   MAX_KEY_COUNT :: 512;
}

MouseState :: struct {
   position:            Vector2;
   positionLastFrame:   Vector2;
   buttonsDown:         [MAX_BUTTON_COUNT] bool;
   buttonsPressed:      [MAX_BUTTON_COUNT] u8;
   buttonsReleased:     [MAX_BUTTON_COUNT] u8;
   wheel:               float;
   horizontalWheel:     float;

   MAX_BUTTON_COUNT :: 16;
}

MouseButton :: enum {
   Button1  :: 0;
   Button2  :: 1;
   Button3  :: 2;
   Button4  :: 3;
   Button5  :: 4;
   Button6  :: 5;
   Button7  :: 6;
   Button8  :: 7;
   Left     :: Button1;
   Right    :: Button2;
   Middle   :: Button3;
}

/// <summary>
/// These are physical keys. these are not characters.
/// the values here corresponds to the key on the us layout.
/// for example KeyboardKey.Q means the key on the top left of the keyboard. doesnt matter what the layout is
/// i created aliases for some keys according to trq layout. they are prefixed with TRQ
/// </summary>
KeyboardKey :: enum {
   Unknown           :: -1;
   Space             :: 32;
   Apostrophe        :: 39;
   Comma             :: 44;
   Minus             :: 45;
   Period            :: 46;
   Slash             :: 47;
   D0                :: 48;
   D1                :: 49;
   D2                :: 50;
   D3                :: 51;
   D4                :: 52;
   D5                :: 53;
   D6                :: 54;
   D7                :: 55;
   D8                :: 56;
   D9                :: 57;
   Semicolon         :: 59;
   Equal             :: 61;
   A                 :: 65;
   B                 :: 66;
   C                 :: 67;
   D                 :: 68;
   E                 :: 69;
   F                 :: 70;
   G                 :: 71;
   H                 :: 72;
   I                 :: 73;
   J                 :: 74;
   K                 :: 75;
   L                 :: 76;
   M                 :: 77;
   N                 :: 78;
   O                 :: 79;
   P                 :: 80;
   Q                 :: 81;
   R                 :: 82;
   S                 :: 83;
   T                 :: 84;
   U                 :: 85;
   V                 :: 86;
   W                 :: 87;
   X                 :: 88;
   Y                 :: 89;
   Z                 :: 90;
   LeftBracket       :: 91;
   Backslash         :: 92;
   RightBracket      :: 93;
   GraveAccent       :: 96;
   World1            :: 161;
   World2            :: 162;
   Escape            :: 256;
   Enter             :: 257;
   Tab               :: 258;
   Backspace         :: 259;
   Insert            :: 260;
   Delete            :: 261;
   Right             :: 262;
   Left              :: 263;
   Down              :: 264;
   Up                :: 265;
   PageUp            :: 266;
   PageDown          :: 267;
   Home              :: 268;
   End               :: 269;
   CapsLock          :: 280;
   ScrollLock        :: 281;
   NumLock           :: 282;
   PrintScreen       :: 283;
   Pause             :: 284;
   F1                :: 290;
   F2                :: 291;
   F3                :: 292;
   F4                :: 293;
   F5                :: 294;
   F6                :: 295;
   F7                :: 296;
   F8                :: 297;
   F9                :: 298;
   F10               :: 299;
   F11               :: 300;
   F12               :: 301;
   F13               :: 302;
   F14               :: 303;
   F15               :: 304;
   F16               :: 305;
   F17               :: 306;
   F18               :: 307;
   F19               :: 308;
   F20               :: 309;
   F21               :: 310;
   F22               :: 311;
   F23               :: 312;
   F24               :: 313;
   F25               :: 314;
   Kp0               :: 320;
   Kp1               :: 321;
   Kp2               :: 322;
   Kp3               :: 323;
   Kp4               :: 324;
   Kp5               :: 325;
   Kp6               :: 326;
   Kp7               :: 327;
   Kp8               :: 328;
   Kp9               :: 329;
   KpDecimal         :: 330;
   KpDivide          :: 331;
   KpMultiply        :: 332;
   KpSubtract        :: 333;
   KpAdd             :: 334;
   KpEnter           :: 335;
   KpEqual           :: 336;
   LeftShift         :: 340;
   LeftControl       :: 341;
   LeftAlt           :: 342;
   LeftSuper         :: 343;
   RightShift        :: 344;
   RightControl      :: 345;
   RightAlt          :: 346;
   RightSuper        :: 347;
   Menu              :: 348;

   // trq equivalents for my own conveinience
   TRQSoftG          :: LeftBracket;
   TRQUe             :: RightBracket;
   TRQSh             :: Semicolon;
   TRQIe             :: Apostrophe;
   TRQComma          :: Backslash;
   TRQOe             :: Comma;
   TRQCh             :: Period;
   TRQDot            :: Slash;
   TRQDenden         :: GraveAccent;
   TRQAngleBracket   :: World1;
}

PolledEventType :: enum {
   None;
   Key;
   MouseButton;
   CursorPosition;
   Scroll;
   Character;
}

// tagged union
PolledEvent :: struct {
   type: PolledEventType;
   union {
      key: struct {
         action: int;
         key: int;
      }

      mouseButton: struct {
         action: int;
         button: int;
      }

      cursorPosition: Vector2;

      scroll: struct {
         yOffset: float;
         xOffset: float;
      }

      character: u32;
   }
}

Int2 :: struct {
   x: int;
   y: int;
}

Window :: struct {
   window:                    *GLFWwindow;
   width:                     int;
   height:                    int;
   title:                     string;
   input:                     Input;
   isFramebufferResized:      bool;
   isFocused:                 bool;
   surface:                   VkSurfaceKHR;

   // swapchain related things
   swapchain:                 VkSwapchainKHR;
   swapchainImages:           [] Image;
   presentMode:               VkPresentModeKHR;

   // per frame buffers for the swapchain
   acquireImageSemaphores:    [] VkSemaphore;   // index using cpuFrameTimeline % count
   queueSubmitSemaphores:     [] VkSemaphore;   // index using cpuFrameTimeline % count
   queueSubmitFences:         [] VkFence;       // index using cpuFrameTimeline % count

   cpuFrameTimeline:          int; // incremented by one each frame.
   swapchainImageIndex:       u32; // output of AcquireSwapchainImage
}

VulkanThings :: struct {
   instance:                                    VkInstance;
   physicalDevice:                              VkPhysicalDevice;
   physicalDeviceProperties:                    VkPhysicalDeviceProperties;
   maxMsaaSamples:                              VkSampleCountFlags;
   graphicsQueueFamilyIndexWithPresentSupport:  u32;
   device:                                      VkDevice;
   vmaAllocator:                                VmaAllocator;
   surfaceFormat:                               VkSurfaceFormatKHR;
   availablePresentModes:                       [] VkPresentModeKHR; // if the user wants to change the present mode, i dont need to requery.
   commandPools:                                [] ApilaDispatch.TLSItem(CommandPool);   // one pool per thread. thread local storages. 0th index is for the main thread.
                                                                  //
                                                                  // this field is meant to be global but it is fine to keep it here
                                                                  // since the whole struct has only one global instance.
   graphicsQueue:                               VkQueue;
   graphicsQueueTimelineSemaphore:              Semaphore;
   graphicsQueueMutex:                          Thread.Mutex;  // well i have the VK_DEVICE_QUEUE_CREATE_INTERNALLY_SYNCHRONIZED_BIT_KHR bit on. so this protects the graphicsQueueTimelineSemaphore variable but
                                                               // this lock still needs to cover the vkQueueSubmit otherwise the submission order and the value in cmd.doneTimelineValue might be out of order
                                                               //          - apila, 28/11/26

   gpuPointerToAllocationInfos:                 Table(u64, AllocationInfo); // storing it in a table so i can free it using the pointer returned by GpuMalloc in GpuFree
   gpuPointerToAllocationInfosMutex:            Thread.Mutex; // i have mutex since GpuMalloc and GpuFree can be accessed from multiple threads

   //
   // descriptor heaps
   //
   // driver reserved ranges start from the end of the user heap!
   // the xDescriptorHeapSize fields contain the size of the whole heap including the driver reserved range
   // so the user heap ends at xDescriptorHeapSize - minxHeapReservedRange
   //
   resourceHeap:                                struct { cpu: *void; gpu: u64; };
   resourceHeapSize:                            int;
   imageDescriptorStride:                       int; // aligned size
   samplerHeap:                                 struct { cpu: *void; gpu: u64; };
   samplerHeapSize:                             int;
   samplerDescriptorStride:                     int; // aligned size
   resourceHeapAllocator:                       DescriptorHeapAllocator;
   samplerHeapAllocator:                        DescriptorHeapAllocator;
   descriptorHeapProperties:                    VkPhysicalDeviceDescriptorHeapPropertiesEXT;
   accelerationStructureProperties:             VkPhysicalDeviceAccelerationStructurePropertiesKHR;
   rayTracingPipelineProperties:                VkPhysicalDeviceRayTracingPipelinePropertiesKHR;

   // these are the only threads where you can record anything to any cmd (in addition to the main thread)
   threads:                                     *ApilaDispatch.ThreadsData;

   // when you GpuMalloc something and want to free it after the gpu is done put it here.
   // they will be GpuFree'd when timelineValue is reached.
   // i think i need one toBeFreedQueue per VkQueue, so in the future if i have multiple queues i need multiple of these as well, i think, idk.
   //                - apila, 27/10/26
   toBeFreedQueue:                              Queue(ToBeFreedItem);
   toBeFreedQueueLock:                          Thread.Mutex;

   // for GpuTimestamp
   timestampPeriod:                             float32; // nanoseconds per tick
   timestampValidBits:                          u32;
}

ToBeFreedItem :: struct {
   // if semaphore reached this value you can free. semaphore >= timelineValue
   timelineValue: u64;
   buffer:        u64;
}

// stores a single VkCommandBuffer and all the command buffers allocated from it
// one instance of this struct is accessed from only one single thread.
// this is meant to be a TLS storage to use with ApilaDispatch
CommandPool :: struct {
   commandPool:   VkCommandPool;
   buffers:       [..] *CommandBuffer; // must be pointer in case the array grows when a command buffer is in use by another thread.
}

CommandBuffer :: struct {
   cmd:                 VkCommandBuffer;
   doneTimelineValue:   u64;  // implicit usage:
                              // when you start recording i set this field to U64_MAX
                              // so that if you start recording again this command buffer will not be picked again
                              // until it finishes executing. i could have created a command buffer state enum or a boolean
                              // "isRecording" but idk man.
                              //       - apila, 26/03/25
   toBeFreedArray:           [..] u64;    // this is similar to VulkanThings.toBeFreedQueue.
                                          // the difference is that you would use this even before you submitted the command buffer.
                                          // so if you write a function that takes a *CommandBuffer and does submit but calls GpuMalloc
                                          // then you can just add it here.
                                          // maybe i will remove VulkanThings.toBeFreedQueue in favor of this.
                                          //       - apila, 28/11/26

   // GpuTimestamp writes query i to timestampQueryPool and copies it to timestampDestinations[i] in Submit.
   // the pool is safe to reset when this command buffer is picked again since it is done executing by then.
   timestampQueryPool:     VkQueryPool; // created on first GpuTimestamp
   timestampDestinations:  [..] u64;
}

MAX_TIMESTAMPS_PER_COMMAND_BUFFER :: 256;

// if semaphore is binary then value field is ignored
// i have this so i can have a unified struct to use in Submit function
Semaphore :: struct {
   semaphore:  VkSemaphore;
   value:      u64;
}

RenderPassAttachmentInfo :: struct {
   image:            *Image;
   hasClearValue:    bool;
   clearValue:       struct {
                        color:      Vector4;
                        depth:      float32;
                        stencil:    u32;
                     };
   imageView:        VkImageView; // if set overrides image.imageView
   resolveImageView: VkImageView; // if null then no resolve
}

RenderPassDescription :: struct {
   colorTargets:        [] RenderPassAttachmentInfo;
   hasDepthTarget:      bool;
   depthTarget:         RenderPassAttachmentInfo;
   hasStencilTarget:    bool;
   stencilTarget:       RenderPassAttachmentInfo;
}

MeshletPipeline :: struct {
   task:       VkShaderEXT;
   mesh:       VkShaderEXT;
   fragment:   VkShaderEXT;
}

ComputePipeline :: struct {
   compute:    VkShaderEXT;
}

MemoryType :: enum {
   Default  :: 0; // cpu visible
   Gpu      :: 1; // not cpu visible (even if it is, cpu says it will not read nor write to the memory)
   Readback :: 2;
}

AllocationInfo :: struct {
   buffer:        VkBuffer;
   allocation:    VmaAllocation;
}

SamplerInfo :: struct {
   magFilter:           VkFilter                = VK_FILTER_LINEAR;
   minFilter:           VkFilter                = VK_FILTER_LINEAR;
   mipmapMode:          VkSamplerMipmapMode     = VK_SAMPLER_MIPMAP_MODE_LINEAR;
   addressModeU:        VkSamplerAddressMode    = VK_SAMPLER_ADDRESS_MODE_REPEAT;
   addressModeV:        VkSamplerAddressMode    = VK_SAMPLER_ADDRESS_MODE_REPEAT;
   addressModeW:        VkSamplerAddressMode    = VK_SAMPLER_ADDRESS_MODE_REPEAT;
   anisotropyEnable:    bool                    = true;
   maxAnisotropy:       float32                 = 8;
   borderColor:         VkBorderColor           = VK_BORDER_COLOR_FLOAT_TRANSPARENT_BLACK;
   compareEnable:       bool                    = false;
   compareOp:           VkCompareOp             = VK_COMPARE_OP_LESS_OR_EQUAL;
}

// globals
vk:                     VulkanThings;
glfwWindowToWindow:     Table(*GLFWwindow, *Window /* allocated on heap (pointer is stable throughout the lifetime of the window) */);

// generic barrier
GpuBarrier :: (cmd: *CommandBuffer, before: VkPipelineStageFlagBits2, after: VkPipelineStageFlagBits2) {
   memoryBarrier: VkMemoryBarrier2 = .{
      sType = VK_STRUCTURE_TYPE_MEMORY_BARRIER_2,
      pNext = null,
      srcStageMask = before,
      srcAccessMask = VK_ACCESS_2_MEMORY_READ_BIT | VK_ACCESS_2_MEMORY_WRITE_BIT,
      dstStageMask = after,
      dstAccessMask = VK_ACCESS_2_MEMORY_READ_BIT | VK_ACCESS_2_MEMORY_WRITE_BIT,
   };

   dependencyInfo: VkDependencyInfo = .{
      sType = VK_STRUCTURE_TYPE_DEPENDENCY_INFO,
      pNext = null,
      memoryBarrierCount = 1,
      pMemoryBarriers = *memoryBarrier,
   };

   vkCmdPipelineBarrier2(cmd.cmd, *dependencyInfo);
}

CalculateMipmapSize :: inline (base: int, mipLevel: int) -> int {
   return max(1, base >> mipLevel);
}

CalculateMipmapExtent :: (size: [3] u32, mipLevel: int) -> [3] u32 {
   return .[
      xx CalculateMipmapSize(size[0], mipLevel),
      xx CalculateMipmapSize(size[1], mipLevel),
      xx CalculateMipmapSize(size[2], mipLevel),
   ];
}

// number of mip levels for a full mip chain (down to 1x1x1)
MipLevelCount :: (width: u32, height: u32, depth: u32 = 1) -> u32 {
   largest := max(max(width, height), depth);
   count: u32 = 1;
   while largest > 1 {
      largest >>= 1;
      count += 1;
   }
   return count;
}

// fills mips 1..mipLevels-1 from mip 0 by successive blits.
// this puts barriers before and after itself as well. we dont know what wrote mip 0 (e.g. CopyToImage) or what will read the image afterwards,
// so they are all commands barriers. thats overkill but mipmaps are generated once, not every frame, so the convenience of not having to put
// the barriers yourself is worth it.
GenerateMipmaps :: (cmd: *CommandBuffer, image: Image, filter := VK_FILTER_LINEAR) {
   assert(image.description.sampleCount == 1);

   formatProperties3: VkFormatProperties3 = .{
      sType = VK_STRUCTURE_TYPE_FORMAT_PROPERTIES_3,
      pNext = null,
   };

   formatProperties2: VkFormatProperties2 = .{
      sType = VK_STRUCTURE_TYPE_FORMAT_PROPERTIES_2,
      pNext = *formatProperties3,
   };

   vkGetPhysicalDeviceFormatProperties2(vk.physicalDevice, image.description.format, *formatProperties2);

   requiredFeatures := VK_FORMAT_FEATURE_2_BLIT_SRC_BIT | VK_FORMAT_FEATURE_2_BLIT_DST_BIT;
   if filter == VK_FILTER_LINEAR  requiredFeatures |= VK_FORMAT_FEATURE_2_SAMPLED_IMAGE_FILTER_LINEAR_BIT;
   assert((formatProperties3.optimalTilingFeatures & requiredFeatures) == requiredFeatures, "format % doesnt support blitting with filter %", image.description.format, filter);

   GpuBarrier(cmd, VK_PIPELINE_STAGE_2_ALL_COMMANDS_BIT, VK_PIPELINE_STAGE_2_TRANSFER_BIT);

   for mip: 1..image.description.mipLevels.(int) - 1 {
      BlitImage(cmd, image, image, mip - 1, mip, filter);

      if mip != image.description.mipLevels - 1 {
         GpuBarrier(cmd, VK_PIPELINE_STAGE_2_TRANSFER_BIT, VK_PIPELINE_STAGE_2_TRANSFER_BIT);
      }
   }

   GpuBarrier(cmd, VK_PIPELINE_STAGE_2_TRANSFER_BIT, VK_PIPELINE_STAGE_2_ALL_COMMANDS_BIT);
}

BlitImage :: (cmd: *CommandBuffer, source: Image, destination: Image, sourceMip: int, destinationMip: int, filter: VkFilter) {
   assert(sourceMip < source.description.mipLevels);
   assert(destinationMip < destination.description.mipLevels);
   assert((source.description.usage & .VK_IMAGE_USAGE_TRANSFER_SRC_BIT) != 0);
   assert((destination.description.usage & .VK_IMAGE_USAGE_TRANSFER_DST_BIT) != 0);
   assert(!(source.image == destination.image && sourceMip == destinationMip));

   blitRegion: VkImageBlit2 = .{
      sType = VK_STRUCTURE_TYPE_IMAGE_BLIT_2,
      pNext = null,
   };

   blitRegion.srcOffsets[0].x = 0;
   blitRegion.srcOffsets[0].y = 0;
   blitRegion.srcOffsets[0].z = 0;

   blitRegion.srcOffsets[1].x = xx CalculateMipmapSize(source.description.size[0], sourceMip);
   blitRegion.srcOffsets[1].y = xx CalculateMipmapSize(source.description.size[1], sourceMip);
   blitRegion.srcOffsets[1].z = xx CalculateMipmapSize(source.description.size[2], sourceMip);

   blitRegion.dstOffsets[0].x = 0;
   blitRegion.dstOffsets[0].y = 0;
   blitRegion.dstOffsets[0].z = 0;

   blitRegion.dstOffsets[1].x = xx CalculateMipmapSize(destination.description.size[0], destinationMip);
   blitRegion.dstOffsets[1].y = xx CalculateMipmapSize(destination.description.size[1], destinationMip);
   blitRegion.dstOffsets[1].z = xx CalculateMipmapSize(destination.description.size[2], destinationMip);

   blitRegion.srcSubresource.aspectMask = FormatAspectMask(source.description.format);
   blitRegion.srcSubresource.baseArrayLayer = 0;
   blitRegion.srcSubresource.layerCount = source.description.arrayLayers;
   blitRegion.srcSubresource.mipLevel = xx sourceMip;

   blitRegion.dstSubresource.aspectMask = FormatAspectMask(destination.description.format);
   blitRegion.dstSubresource.baseArrayLayer = 0;
   blitRegion.dstSubresource.layerCount = destination.description.arrayLayers;
   blitRegion.dstSubresource.mipLevel = xx destinationMip;

   blitInfo: VkBlitImageInfo2 = .{
      sType = VK_STRUCTURE_TYPE_BLIT_IMAGE_INFO_2,
      pNext = null,
      dstImage = destination.image,
      dstImageLayout = VK_IMAGE_LAYOUT_GENERAL,
      srcImage = source.image,
      srcImageLayout = VK_IMAGE_LAYOUT_GENERAL,
      filter = filter,
      regionCount = 1,
      pRegions = *blitRegion
   };

   vkCmdBlitImage2(cmd.cmd, *blitInfo);
}

// bytes per texel for uncompressed color formats
FormatTexelSize :: (format: VkFormat) -> int {
   if format == {
      case .VK_FORMAT_R4G4_UNORM_PACK8;           return 1;
      case .VK_FORMAT_R4G4B4A4_UNORM_PACK16;      return 2;
      case .VK_FORMAT_B4G4R4A4_UNORM_PACK16;      return 2;
      case .VK_FORMAT_R5G6B5_UNORM_PACK16;        return 2;
      case .VK_FORMAT_B5G6R5_UNORM_PACK16;        return 2;
      case .VK_FORMAT_R5G5B5A1_UNORM_PACK16;      return 2;
      case .VK_FORMAT_B5G5R5A1_UNORM_PACK16;      return 2;
      case .VK_FORMAT_A1R5G5B5_UNORM_PACK16;      return 2;
      case .VK_FORMAT_R8_UNORM;                   return 1;
      case .VK_FORMAT_R8_SNORM;                   return 1;
      case .VK_FORMAT_R8_USCALED;                 return 1;
      case .VK_FORMAT_R8_SSCALED;                 return 1;
      case .VK_FORMAT_R8_UINT;                    return 1;
      case .VK_FORMAT_R8_SINT;                    return 1;
      case .VK_FORMAT_R8_SRGB;                    return 1;
      case .VK_FORMAT_R8G8_UNORM;                 return 2;
      case .VK_FORMAT_R8G8_SNORM;                 return 2;
      case .VK_FORMAT_R8G8_USCALED;               return 2;
      case .VK_FORMAT_R8G8_SSCALED;               return 2;
      case .VK_FORMAT_R8G8_UINT;                  return 2;
      case .VK_FORMAT_R8G8_SINT;                  return 2;
      case .VK_FORMAT_R8G8_SRGB;                  return 2;
      case .VK_FORMAT_R8G8B8_UNORM;               return 3;
      case .VK_FORMAT_R8G8B8_SNORM;               return 3;
      case .VK_FORMAT_R8G8B8_USCALED;             return 3;
      case .VK_FORMAT_R8G8B8_SSCALED;             return 3;
      case .VK_FORMAT_R8G8B8_UINT;                return 3;
      case .VK_FORMAT_R8G8B8_SINT;                return 3;
      case .VK_FORMAT_R8G8B8_SRGB;                return 3;
      case .VK_FORMAT_B8G8R8_UNORM;               return 3;
      case .VK_FORMAT_B8G8R8_SNORM;               return 3;
      case .VK_FORMAT_B8G8R8_USCALED;             return 3;
      case .VK_FORMAT_B8G8R8_SSCALED;             return 3;
      case .VK_FORMAT_B8G8R8_UINT;                return 3;
      case .VK_FORMAT_B8G8R8_SINT;                return 3;
      case .VK_FORMAT_B8G8R8_SRGB;                return 3;
      case .VK_FORMAT_R8G8B8A8_UNORM;             return 4;
      case .VK_FORMAT_R8G8B8A8_SNORM;             return 4;
      case .VK_FORMAT_R8G8B8A8_USCALED;           return 4;
      case .VK_FORMAT_R8G8B8A8_SSCALED;           return 4;
      case .VK_FORMAT_R8G8B8A8_UINT;              return 4;
      case .VK_FORMAT_R8G8B8A8_SINT;              return 4;
      case .VK_FORMAT_R8G8B8A8_SRGB;              return 4;
      case .VK_FORMAT_B8G8R8A8_UNORM;             return 4;
      case .VK_FORMAT_B8G8R8A8_SNORM;             return 4;
      case .VK_FORMAT_B8G8R8A8_USCALED;           return 4;
      case .VK_FORMAT_B8G8R8A8_SSCALED;           return 4;
      case .VK_FORMAT_B8G8R8A8_UINT;              return 4;
      case .VK_FORMAT_B8G8R8A8_SINT;              return 4;
      case .VK_FORMAT_B8G8R8A8_SRGB;              return 4;
      case .VK_FORMAT_A8B8G8R8_UNORM_PACK32;      return 4;
      case .VK_FORMAT_A8B8G8R8_SNORM_PACK32;      return 4;
      case .VK_FORMAT_A8B8G8R8_USCALED_PACK32;    return 4;
      case .VK_FORMAT_A8B8G8R8_SSCALED_PACK32;    return 4;
      case .VK_FORMAT_A8B8G8R8_UINT_PACK32;       return 4;
      case .VK_FORMAT_A8B8G8R8_SINT_PACK32;       return 4;
      case .VK_FORMAT_A8B8G8R8_SRGB_PACK32;       return 4;
      case .VK_FORMAT_A2R10G10B10_UNORM_PACK32;   return 4;
      case .VK_FORMAT_A2R10G10B10_SNORM_PACK32;   return 4;
      case .VK_FORMAT_A2R10G10B10_USCALED_PACK32; return 4;
      case .VK_FORMAT_A2R10G10B10_SSCALED_PACK32; return 4;
      case .VK_FORMAT_A2R10G10B10_UINT_PACK32;    return 4;
      case .VK_FORMAT_A2R10G10B10_SINT_PACK32;    return 4;
      case .VK_FORMAT_A2B10G10R10_UNORM_PACK32;   return 4;
      case .VK_FORMAT_A2B10G10R10_SNORM_PACK32;   return 4;
      case .VK_FORMAT_A2B10G10R10_USCALED_PACK32; return 4;
      case .VK_FORMAT_A2B10G10R10_SSCALED_PACK32; return 4;
      case .VK_FORMAT_A2B10G10R10_UINT_PACK32;    return 4;
      case .VK_FORMAT_A2B10G10R10_SINT_PACK32;    return 4;
      case .VK_FORMAT_R16_UNORM;                  return 2;
      case .VK_FORMAT_R16_SNORM;                  return 2;
      case .VK_FORMAT_R16_USCALED;                return 2;
      case .VK_FORMAT_R16_SSCALED;                return 2;
      case .VK_FORMAT_R16_UINT;                   return 2;
      case .VK_FORMAT_R16_SINT;                   return 2;
      case .VK_FORMAT_R16_SFLOAT;                 return 2;
      case .VK_FORMAT_R16G16_UNORM;               return 4;
      case .VK_FORMAT_R16G16_SNORM;               return 4;
      case .VK_FORMAT_R16G16_USCALED;             return 4;
      case .VK_FORMAT_R16G16_SSCALED;             return 4;
      case .VK_FORMAT_R16G16_UINT;                return 4;
      case .VK_FORMAT_R16G16_SINT;                return 4;
      case .VK_FORMAT_R16G16_SFLOAT;              return 4;
      case .VK_FORMAT_R16G16B16_UNORM;            return 6;
      case .VK_FORMAT_R16G16B16_SNORM;            return 6;
      case .VK_FORMAT_R16G16B16_USCALED;          return 6;
      case .VK_FORMAT_R16G16B16_SSCALED;          return 6;
      case .VK_FORMAT_R16G16B16_UINT;             return 6;
      case .VK_FORMAT_R16G16B16_SINT;             return 6;
      case .VK_FORMAT_R16G16B16_SFLOAT;           return 6;
      case .VK_FORMAT_R16G16B16A16_UNORM;         return 8;
      case .VK_FORMAT_R16G16B16A16_SNORM;         return 8;
      case .VK_FORMAT_R16G16B16A16_USCALED;       return 8;
      case .VK_FORMAT_R16G16B16A16_SSCALED;       return 8;
      case .VK_FORMAT_R16G16B16A16_UINT;          return 8;
      case .VK_FORMAT_R16G16B16A16_SINT;          return 8;
      case .VK_FORMAT_R16G16B16A16_SFLOAT;        return 8;
      case .VK_FORMAT_R32_UINT;                   return 4;
      case .VK_FORMAT_R32_SINT;                   return 4;
      case .VK_FORMAT_R32_SFLOAT;                 return 4;
      case .VK_FORMAT_R32G32_UINT;                return 8;
      case .VK_FORMAT_R32G32_SINT;                return 8;
      case .VK_FORMAT_R32G32_SFLOAT;              return 8;
      case .VK_FORMAT_R32G32B32_UINT;             return 12;
      case .VK_FORMAT_R32G32B32_SINT;             return 12;
      case .VK_FORMAT_R32G32B32_SFLOAT;           return 12;
      case .VK_FORMAT_R32G32B32A32_UINT;          return 16;
      case .VK_FORMAT_R32G32B32A32_SINT;          return 16;
      case .VK_FORMAT_R32G32B32A32_SFLOAT;        return 16;
      case .VK_FORMAT_R64_UINT;                   return 8;
      case .VK_FORMAT_R64_SINT;                   return 8;
      case .VK_FORMAT_R64_SFLOAT;                 return 8;
      case .VK_FORMAT_R64G64_UINT;                return 16;
      case .VK_FORMAT_R64G64_SINT;                return 16;
      case .VK_FORMAT_R64G64_SFLOAT;              return 16;
      case .VK_FORMAT_R64G64B64_UINT;             return 24;
      case .VK_FORMAT_R64G64B64_SINT;             return 24;
      case .VK_FORMAT_R64G64B64_SFLOAT;           return 24;
      case .VK_FORMAT_R64G64B64A64_UINT;          return 32;
      case .VK_FORMAT_R64G64B64A64_SINT;          return 32;
      case .VK_FORMAT_R64G64B64A64_SFLOAT;        return 32;
      case .VK_FORMAT_B10G11R11_UFLOAT_PACK32;    return 4;
      case .VK_FORMAT_E5B9G9R9_UFLOAT_PACK32;     return 4;

      case .VK_FORMAT_D16_UNORM;                  return 2;
      case .VK_FORMAT_X8_D24_UNORM_PACK32;        return 4;
      case .VK_FORMAT_D32_SFLOAT;                 return 4;
      case .VK_FORMAT_S8_UINT;                    return 1;
   }

   assert(false, "FormatTexelSize: unsupported format %", format);
   return 0;
}

IsDepthFormat :: (format: VkFormat) -> bool {
   return (FormatAspectMask(format) & VK_IMAGE_ASPECT_DEPTH_BIT) != 0;
}

FormatAspectMask :: (format: VkFormat) -> VkImageAspectFlags {
   if format == {
      case .VK_FORMAT_D16_UNORM;             #through;
      case .VK_FORMAT_X8_D24_UNORM_PACK32;   #through;
      case .VK_FORMAT_D32_SFLOAT;
         return VK_IMAGE_ASPECT_DEPTH_BIT;

      case .VK_FORMAT_S8_UINT;
         return VK_IMAGE_ASPECT_STENCIL_BIT;

      case .VK_FORMAT_D16_UNORM_S8_UINT;     #through;
      case .VK_FORMAT_D24_UNORM_S8_UINT;     #through;
      case .VK_FORMAT_D32_SFLOAT_S8_UINT;
         return VK_IMAGE_ASPECT_DEPTH_BIT | VK_IMAGE_ASPECT_STENCIL_BIT;
   }

   return VK_IMAGE_ASPECT_COLOR_BIT;
}

// vulkan wants exactly one aspect for sampled/storage views and for image to memory copies.
// for combined depth+stencil formats this picks depth.
FormatSingleAspect :: (format: VkFormat) -> VkImageAspectFlags {
   aspect := FormatAspectMask(format);
   if (aspect & VK_IMAGE_ASPECT_DEPTH_BIT) return VK_IMAGE_ASPECT_DEPTH_BIT;
   return aspect;
}

GetAllocationInfo :: (address: u64) -> AllocationInfo #expand {
   Thread.lock(*vk.gpuPointerToAllocationInfosMutex);
   ok, allocationInfo := table_find(*vk.gpuPointerToAllocationInfos, address);
   Thread.unlock(*vk.gpuPointerToAllocationInfosMutex);

   assert(ok, "the gpu pointer was not allocated by GpuMalloc. address: %", address);
   return allocationInfo;
}

// if depth+stencil this copies depth. maybe i need a CopyStencilImageToBuffer for stencil (this would be only needed for depth+stencil, if just stencil then this function already works).
//       - apila, 01/11/26
CopyImageToBuffer :: (cmd: *CommandBuffer, source: Image, destination: u64, mip := 0) {
   assert(mip < source.description.mipLevels);

   size := CalculateMipmapExtent(source.description.size, mip);
   byteSize := FormatTexelSize(source.description.format) * size[0] * size[1] * size[2] * source.description.arrayLayers;

   region: VkDeviceMemoryImageCopyKHR = .{
      sType = VK_STRUCTURE_TYPE_DEVICE_MEMORY_IMAGE_COPY_KHR,
      pNext = null,
      addressRange = .{ address = destination, size = xx byteSize },
      addressFlags = GPU_MALLOC_ADDRESS_FLAGS,
      addressRowLength = 0,
      addressImageHeight = 0,
      imageSubresource = .{
         aspectMask = FormatSingleAspect(source.description.format),
         mipLevel = xx mip,
         baseArrayLayer = 0,
         layerCount = source.description.arrayLayers,
      },
      imageLayout = VK_IMAGE_LAYOUT_GENERAL,
      imageOffset = .{ 0, 0, 0 },
      imageExtent = .{ size[0], size[1], size[2] },
   };

   copyInfo: VkCopyDeviceMemoryImageInfoKHR = .{
      sType = VK_STRUCTURE_TYPE_COPY_DEVICE_MEMORY_IMAGE_INFO_KHR,
      pNext = null,
      image = source.image,
      regionCount = 1,
      pRegions = *region,
   };

   vkCmdCopyImageToMemoryKHR(cmd.cmd, *copyInfo);
}

// copies the whole mip level
CopyToImage :: (cmd: *CommandBuffer, source: u64, destination: Image, mip := 0) {
   CopyToImage(cmd, source, destination, .[0, 0, 0], CalculateMipmapExtent(destination.description.size, mip), mip);
}

// read comment of CopyImageToBuffer
CopyToImage :: (cmd: *CommandBuffer, source: u64, destination: Image, offset: [3] s32, extent: [3] u32, mip := 0) {
   assert(mip < destination.description.mipLevels);

   byteSize := FormatTexelSize(destination.description.format) * extent[0] * extent[1] * extent[2] * destination.description.arrayLayers;

   region: VkDeviceMemoryImageCopyKHR = .{
      sType = VK_STRUCTURE_TYPE_DEVICE_MEMORY_IMAGE_COPY_KHR,
      pNext = null,
      addressRange = .{ address = source, size = xx byteSize },
      addressFlags = GPU_MALLOC_ADDRESS_FLAGS,
      addressRowLength = 0,
      addressImageHeight = 0,
      imageSubresource = .{
         aspectMask = FormatSingleAspect(destination.description.format),
         mipLevel = xx mip,
         baseArrayLayer = 0,
         layerCount = destination.description.arrayLayers,
      },
      imageLayout = VK_IMAGE_LAYOUT_GENERAL,
      imageOffset = .{ offset[0], offset[1], offset[2] },
      imageExtent = .{ extent[0], extent[1], extent[2] },
   };

   copyInfo: VkCopyDeviceMemoryImageInfoKHR = .{
      sType = VK_STRUCTURE_TYPE_COPY_DEVICE_MEMORY_IMAGE_INFO_KHR,
      pNext = null,
      image = destination.image,
      regionCount = 1,
      pRegions = *region,
   };

   vkCmdCopyMemoryToImageKHR(cmd.cmd, *copyInfo);
}

DispatchMesh :: (cmd: *CommandBuffer, taskDataPointer: u64, meshDataPointer: u64, fragmentDataPointer: u64, x: u32, y: u32, z: u32) {
   data := u64.[
      taskDataPointer,
      meshDataPointer,
      fragmentDataPointer
   ];

   pushDataInfo: VkPushDataInfoEXT = .{
      sType = VK_STRUCTURE_TYPE_PUSH_DATA_INFO_EXT,
      pNext = null,
      offset = 0,
      data = .{ data.data, data.count * size_of(u64) }
   };

   vkCmdPushDataEXT(cmd.cmd, *pushDataInfo);
   vkCmdDrawMeshTasksEXT(cmd.cmd, x, y, z);
}

// argumentsPointer points to an IndirectDispatchArguments.
// the barrier between the shader that writes the arguments and this call needs VK_PIPELINE_STAGE_2_DRAW_INDIRECT_BIT in its after stage.
DispatchMeshIndirect :: (cmd: *CommandBuffer, taskDataPointer: u64, meshDataPointer: u64, fragmentDataPointer: u64, argumentsPointer: u64) {
   data := u64.[
      taskDataPointer,
      meshDataPointer,
      fragmentDataPointer
   ];

   pushDataInfo: VkPushDataInfoEXT = .{
      sType = VK_STRUCTURE_TYPE_PUSH_DATA_INFO_EXT,
      pNext = null,
      offset = 0,
      data = .{ data.data, data.count * size_of(u64) }
   };

   drawIndirectInfo: VkDrawIndirect2InfoKHR = .{
      sType = VK_STRUCTURE_TYPE_DRAW_INDIRECT_2_INFO_KHR,
      pNext = null,
      addressRange = .{ address = argumentsPointer, size = size_of(IndirectDispatchArguments), stride = size_of(IndirectDispatchArguments) },
      addressFlags = GPU_MALLOC_ADDRESS_FLAGS,
      drawCount = 1,
   };

   vkCmdPushDataEXT(cmd.cmd, *pushDataInfo);
   vkCmdDrawMeshTasksIndirect2EXT(cmd.cmd, *drawIndirectInfo);
}

BindMeshletPipeline :: (cmd: *CommandBuffer, pipeline: MeshletPipeline) {
   // Validation Error: [ VUID_Undefined ] | MessageID = 0x79de34d4
   // vkCmdDrawMeshTasksEXT(): There is no graphics pipeline bound and vkCmdBindShadersEXT() was not called with stage VK_SHADER_STAGE_VERTEX_BIT and either VK_NULL_HANDLE
   // or a valid VK_SHADER_STAGE_VERTEX_BIT shader (Even if you are using a mesh shader, a VK_NULL_HANDLE must be bound to the vertex stage).
   STAGE_COUNT: u32 : 3 + 1; // +1 for vertex stage

   stages: [STAGE_COUNT] VkShaderStageFlags = .[
      VK_SHADER_STAGE_TASK_BIT_EXT,
      VK_SHADER_STAGE_MESH_BIT_EXT,
      VK_SHADER_STAGE_FRAGMENT_BIT,
      VK_SHADER_STAGE_VERTEX_BIT
   ];

   shaders: [STAGE_COUNT] VkShaderEXT = .[
      pipeline.task,
      pipeline.mesh,
      pipeline.fragment,
      null
   ];

   vkCmdBindShadersEXT(cmd.cmd, STAGE_COUNT, stages.data, shaders.data);
}

ImageDescriptionToVkImageCreateInfo :: (description: ImageDescription) -> VkImageCreateInfo {
   return .{
      sType = VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO,
      pNext = null,
      flags = 0,
      imageType = VK_IMAGE_TYPE_2D, // i should store the type in ImageDescription if i want to have non 2D images.
      format = description.format,
      extent = .{ description.size[0], description.size[1], description.size[2] },
      mipLevels = description.mipLevels,
      arrayLayers = description.arrayLayers,
      samples = xx description.sampleCount,
      tiling = VK_IMAGE_TILING_OPTIMAL,
      usage = description.usage,
      sharingMode = VK_SHARING_MODE_EXCLUSIVE,
      queueFamilyIndexCount = 0,  // ignored since sharingMode is VkSharingMode.Exclusive
      pQueueFamilyIndices = null, // ignored since sharingMode is VkSharingMode.Exclusive
      initialLayout = VK_IMAGE_LAYOUT_UNDEFINED,
   };
}

// get the size and aligment requirements for an image thats stored in a buffer of type MemoryType.Gpu.
// optimal tiling so it is driver dependent and needs to be queried
GetImageSizeAndAlignment :: (description: ImageDescription) -> size: int, alignment: int  {
   imageCreateInfo := ImageDescriptionToVkImageCreateInfo(description);

   imageMemoryRequirements: VkDeviceImageMemoryRequirements = .{
      sType = VK_STRUCTURE_TYPE_DEVICE_IMAGE_MEMORY_REQUIREMENTS,
      pNext = null,
      pCreateInfo = *imageCreateInfo,
      planeAspect = 0, // ignored since pCreateInfo->tiling is not VK_IMAGE_TILING_DRM_FORMAT_MODIFIER_EXT, and pCreateInfo->flags has VK_IMAGE_CREATE_DISJOINT_BIT not set
   };

   memoryRequirements: VkMemoryRequirements2;
   vkGetDeviceImageMemoryRequirements(vk.device, *imageMemoryRequirements, *memoryRequirements);
   return xx memoryRequirements.memoryRequirements.size, xx memoryRequirements.memoryRequirements.alignment;
}

CreateImageViewOverEntireImage :: (image: VkImage, description: ImageDescription) -> VkImageView {
   imageViewCreateInfo: VkImageViewCreateInfo = .{
      sType = VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO,
      pNext = null,
      image = image,
      viewType = VK_IMAGE_VIEW_TYPE_2D,
      format = description.format,
      components = .{
         r = VK_COMPONENT_SWIZZLE_IDENTITY,
         g = VK_COMPONENT_SWIZZLE_IDENTITY,
         b = VK_COMPONENT_SWIZZLE_IDENTITY,
         a = VK_COMPONENT_SWIZZLE_IDENTITY,
      },
      subresourceRange = .{
         aspectMask = FormatAspectMask(description.format),
         baseMipLevel = 0,
         levelCount = description.mipLevels,
         baseArrayLayer = 0,
         layerCount = description.arrayLayers,
      },
   };

   outImageView: VkImageView;
   vkResult := vkCreateImageView(vk.device, *imageViewCreateInfo, null, *outImageView);
   assert(vkResult == VK_SUCCESS);

   return outImageView;
}

CursorMode :: enum #specified {
   Normal      :: GLFW_CURSOR_NORMAL;
   Hidden      :: GLFW_CURSOR_HIDDEN;
   Disabled    :: GLFW_CURSOR_DISABLED;
   Captured    :: GLFW_CURSOR_CAPTURED;
}

SetCursorMode :: (window: *Window, mode: CursorMode) {
   glfwSetInputMode(window.window, GLFW_CURSOR, xx mode);
}

// destroys whatever CreateImage has created.
// this doesnt free the buffer, you need to call GpuFree for that
DestroyImage :: (image: Image) {
   vkDestroyImageView(vk.device, image.view, null);
   vkDestroyImage(vk.device, image.image, null);
}

CreateImage :: (gpuPointer: u64, description: ImageDescription, debugName := "") -> Image {
   allocationInfo := GetAllocationInfo(gpuPointer);

   imageCreateInfo := ImageDescriptionToVkImageCreateInfo(description);
   outImage: VkImage;
   vmaCreateAliasingImage2(vk.vmaAllocator, allocationInfo.allocation, 0, *imageCreateInfo, *outImage);

   // idk why i create this here. i guess just for completeness of Image struct
   imageView := CreateImageViewOverEntireImage(outImage, description);

   // transition layout to general
   {
      cmd := StartCommandRecording();
      defer Submit(cmd);

      barrier: VkImageMemoryBarrier2 = .{
         sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER_2,
         pNext = null,
         oldLayout = VK_IMAGE_LAYOUT_UNDEFINED,
         newLayout = VK_IMAGE_LAYOUT_GENERAL,
         srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
         dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
         image = outImage,
         subresourceRange = .{
            aspectMask = FormatAspectMask(description.format),
            baseMipLevel = 0,
            levelCount = description.mipLevels,
            baseArrayLayer = 0,
            layerCount = description.arrayLayers
         },
         srcAccessMask = VK_ACCESS_2_MEMORY_WRITE_BIT,
         srcStageMask = VK_PIPELINE_STAGE_2_ALL_COMMANDS_BIT,
         dstAccessMask = VK_ACCESS_2_MEMORY_READ_BIT,
         dstStageMask = VK_PIPELINE_STAGE_2_ALL_COMMANDS_BIT,
      };

      dependencyInfo: VkDependencyInfo = .{
         sType = VK_STRUCTURE_TYPE_DEPENDENCY_INFO,
         pNext = null,
         imageMemoryBarrierCount = 1,
         pImageMemoryBarriers = *barrier
      };

      vkCmdPipelineBarrier2(cmd.cmd, *dependencyInfo);
   }

   return .{
      image = outImage,
      description = description,
      view = imageView,
      memory = gpuPointer,
      debugName = debugName
   };
}

// used in WriteImageDescriptors, VkResourceDescriptorInfoEXT.
// if an image used in both ways then you have to create two descriptors for the same image.
// for example a compute shader uses the image as Storage and then later you use it in a fragment shader as Sampled.
// in that case you create two descriptors with different ImageDescriptorType.
ImageDescriptorType :: enum #specified {
   Sampled :: VkDescriptorType.VK_DESCRIPTOR_TYPE_SAMPLED_IMAGE;
   Storage :: VkDescriptorType.VK_DESCRIPTOR_TYPE_STORAGE_IMAGE;
}

//
// the new design of this function:
// since now i have other resource types than just images, i need to do something about it.
// i was thinking about paritioning the heap for each resource type but i dont think that scales
// and even if you have sapce on the heap if you partition poorly you might run out of space within a partition.
// im thinking to use the whole partition for every resource type. there will be fragmentation if the descriptor sizes
// do not match (which is the case for my driver) but not a big deal. and i am thinking about passing the indices to the shader (this is how i will design the compiler).
// i think i will have the user of this library to work with offsets rather than indices (because they vary depending on the resource):
//       // for each resource type an overload
//       WriteResourceDescriptor :: (offset: int, descriptor: [] Image);
//       WriteResourceDescriptor :: (offset: int, descriptor: [] AccelerationStructure);
//
// the user has to know the size of each descriptor to be able to use these functions and also to determine the index to pass data to the shader
// now i think about it maybe using indices is not a great idea if everything is offset based, it just creates an additional friction without a benefit.
// yea i think offsets are definitely better since we dont need to deal with artificial indices that doesnt really mean anything since there multiple types of resources with varying sizes.
//
// i found out that you can "lie" in the spirv that the stride of the descriptor is 1. you dont need to create a OpRuntimeArray of u8.
// i found out because this is what glsl does if you do:
//    layout(descriptor_heap, descriptor_stride = 1)
// it keeps the underlying type the same but doesnt use the result of OpConstantSizeOf thingy but passes one. which is a lie but works i guess.
// this should be really easy to implement to my compiler Clueless. i think i can have a module parameter that tells what the indexing mode of the resource/sampler heaps be.
//          - apila, 27/06/26
//
// there are two approaches to how you handle the data inside the descriptor heap.
// in spirv if you set the types using OpConstantSizeOfEXT, OpTypeAccelerationStructureKHR, OpTypeImage
// then when you do access chain OpUntypedAccessChainKHR, the number you provide is the index of the resource.
// the thing is if you have multiple kinds of resources (acceleration structure + images) then when you are sending which resource
// you want to use to the shader, you must provide the index offset for that resource type, this is not hard to calculate but feels weird
// as you divide the offset by the size of the resource descriptor.
// the second approach is to only have one OpTypeRuntimeArray of type u8 for all resource types (one array view entire resource heap).
// if you do this then you would need to send the byte offset of the resource within the resource heap rather than the index of it.
//             - apila, 27/06/26
//
// sort of the equivalent of:
//    textureHeap[index] = gpuTextureViewDescriptor(texture, { .format = FORMAT_RGBA8_UNORM });
// in no graphics api blog post (https://www.sebastianaaltonen.com/blog/no-graphics-api)
//
// usage idea in game engine: use StableIndexArray to store your image descriptors
// so it works out of the box with deleting/adding new images. for example when you load a new scene
//
//
// change in design:
// the library will be responsible for managing the descriptors. so i need a heap allocator in the library that will return the offset when it writes descriptors (rather than taking it as a parameter).
// why i need this is that, i wanted to integrate imgui, but imgui also needs to upload images, so imgui and your game needs to agree on something. which means you either need to complicate
// the imgui backend, so that it understand your images and doesnt corrupt them, and vice versa your game needs to be aware of imgui images so your game doesnt corrupt imgui images.
// which is a nightmare. there are two solutions:
//    - let the user create multiple descriptor heaps. imgui and the game would simply use seperate heaps.
//    - let the library handle descriptor allocations.
//
// since the idea of descriptor heaps is to kind of have only one for your entire program, i lean towards to the second one. it is also easier for your game to use the library.
// because a game only cares about a handle to the image, it doesnt care where/how it ends up in the heap or what its alignment must be. so i think second solution is a clear winner here.
//          - apila, 22/10/26
//
//
// change in design:
// acceleration structures dont have descriptors anymore, the shader gets the address of the acceleration structure (AccelerationStructure.address)
// through the shader data pointer instead. so the resource heap only has image descriptors and the sampler heap only has sampler descriptors.
// since every heap has only one descriptor type, both heaps work with indices now rather than byte offsets.
//       - apila, 07/11/26
//

// gets the descriptors, finds a place on the heap to store all of them contiguously and returns the index of the first descriptor.
// the index of the other descriptors is simply: index + i, where i is the index in the descriptors array.
WriteImageDescriptors :: (descriptors: [] Image, type: ImageDescriptorType) -> index: int {
   index := DescriptorHeapAlloc(*vk.resourceHeapAllocator, descriptors.count);
   WriteImageDescriptors(index, descriptors, type);
   return index;
}

// same as WriteImageDescriptors but for the sampler heap.
WriteSamplerDescriptors :: (descriptors: [] SamplerInfo) -> index: int {
   index := DescriptorHeapAlloc(*vk.samplerHeapAllocator, descriptors.count);
   WriteSamplerDescriptors(index, descriptors);
   return index;
}

// frees the descriptors written by WriteImageDescriptors.
// index is the value returned by WriteImageDescriptors.
// the user is responsible for making sure that the gpu is done with the descriptors before erasing them.
EraseImageDescriptors :: (index: int) {
   DescriptorHeapFree(*vk.resourceHeapAllocator, index);
}

// frees the descriptors written by WriteSamplerDescriptors.
// index is the value returned by WriteSamplerDescriptors.
// the user is responsible for making sure that the gpu is done with the descriptors before erasing them.
EraseSamplerDescriptors :: (index: int) {
   DescriptorHeapFree(*vk.samplerHeapAllocator, index);
}

IDENTITY_TRANSFORM_MATRIX :: VkTransformMatrixKHR.{
   matrix = .[
      .[1.0, 0.0, 0.0, 0.0],
      .[0.0, 1.0, 0.0, 0.0],
      .[0.0, 0.0, 1.0, 0.0]
   ]
};

AccelerationStructureSizes :: struct {
   accelerationStructureSize:            int;
   updateScratchSize:                    int;
   buildScratchSize:                     int;
}

// acceleration structure alignment is a spec reqiurement, not a driver dependent thing.
ACCELERATION_STRUCTURE_ALIGNMENT :: 256;

// i have this because i dont want the user code to access the "vk" global.
GetScratchAlignment :: () -> int #expand {
   return vk.accelerationStructureProperties.minAccelerationStructureScratchOffsetAlignment;
}

GetBLASSizes :: (description: *BLASDescription) -> AccelerationStructureSizes {
   geometryInfos := NewArray(description.geometries.count, VkAccelerationStructureGeometryKHR,, temp);
   primitiveCounts := NewArray(description.geometries.count, u32,, temp);

   for description.geometries {
      assert(it.vertexCount > 0, "vertexCount: %", it.vertexCount);
      assert(it.primitiveCount > 0, "primitiveCount: %", it.primitiveCount);

      geometryInfos[it_index] = .{
         sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_KHR,
         pNext = null,
         geometryType = VK_GEOMETRY_TYPE_TRIANGLES_KHR,
         flags = ifx it.opaque then VK_GEOMETRY_OPAQUE_BIT_KHR else 0,
         geometry.triangles = .{
            sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_TRIANGLES_DATA_KHR,
            pNext = null,
            vertexFormat = it.vertexFormat,
            vertexData.deviceAddress = it.vertexData,
            vertexStride = xx it.vertexStride,
            maxVertex = xx (it.vertexCount - 1),
            indexType = it.indexType,
            indexData.deviceAddress = it.indexData,
            transformData.deviceAddress = it.transform,
         }
      };

      primitiveCounts[it_index] = xx it.primitiveCount;
   }

   buildGeometryInfo: VkAccelerationStructureBuildGeometryInfoKHR = .{
      sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_GEOMETRY_INFO_KHR,
      pNext = null,
      type = VK_ACCELERATION_STRUCTURE_TYPE_BOTTOM_LEVEL_KHR,
      flags = description.flags,
      // mode = VK_BUILD_ACCELERATION_STRUCTURE_MODE_BUILD_KHR,   // ignored by vkGetAccelerationStructureBuildSizesKHR
      // srcAccelerationStructure = null,                         // ignored by vkGetAccelerationStructureBuildSizesKHR
      // dstAccelerationStructure = null,                         // ignored by vkGetAccelerationStructureBuildSizesKHR
      geometryCount = xx geometryInfos.count,
      pGeometries = geometryInfos.data,
      ppGeometries = null,
      // scratchData.deviceAddress = 0,                           // ignored by vkGetAccelerationStructureBuildSizesKHR
   };

   sizeInfo: VkAccelerationStructureBuildSizesInfoKHR = .{
      sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_SIZES_INFO_KHR,
      pNext = null,
   };

   vkGetAccelerationStructureBuildSizesKHR(
      vk.device,
      VK_ACCELERATION_STRUCTURE_BUILD_TYPE_DEVICE_KHR,
      *buildGeometryInfo,
      primitiveCounts.data,
      *sizeInfo
   );

   result: AccelerationStructureSizes = .{
      accelerationStructureSize = xx sizeInfo.accelerationStructureSize,
      updateScratchSize = xx sizeInfo.updateScratchSize,
      buildScratchSize = xx sizeInfo.buildScratchSize,
   };

   description.sizeCache = result;
   return result;
}

TLASDescription :: struct {
    maxInstances: int;
    flags:        VkBuildAccelerationStructureFlagsKHR = VK_BUILD_ACCELERATION_STRUCTURE_PREFER_FAST_TRACE_BIT_KHR;
}

GetTLASSizes :: (description: TLASDescription) -> AccelerationStructureSizes {
   assert(description.maxInstances > 0, "maxInstances: %", description.maxInstances);

   geometryInfo: VkAccelerationStructureGeometryKHR = .{
      sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_KHR,
      pNext = null,
      geometryType = VK_GEOMETRY_TYPE_INSTANCES_KHR,
      flags = 0,
      geometry.instances = .{
         sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_INSTANCES_DATA_KHR,
         pNext = null,
         arrayOfPointers = xx false,
         // data.deviceAddress = 0,                                  // ignored by vkGetAccelerationStructureBuildSizesKHR
      }
   };

   buildGeometryInfo: VkAccelerationStructureBuildGeometryInfoKHR = .{
      sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_GEOMETRY_INFO_KHR,
      pNext = null,
      type = VK_ACCELERATION_STRUCTURE_TYPE_TOP_LEVEL_KHR,
      flags = description.flags,
      // mode = VK_BUILD_ACCELERATION_STRUCTURE_MODE_BUILD_KHR,
      // srcAccelerationStructure = null,
      // dstAccelerationStructure = null,
      geometryCount = 1,
      pGeometries = *geometryInfo,
      ppGeometries = null,
      // scratchData.deviceAddress = 0,
   };

   sizeInfo: VkAccelerationStructureBuildSizesInfoKHR = .{
      sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_SIZES_INFO_KHR,
      pNext = null,
   };

   primitiveCount: u32 = xx description.maxInstances;

   vkGetAccelerationStructureBuildSizesKHR(
      vk.device,
      VK_ACCELERATION_STRUCTURE_BUILD_TYPE_DEVICE_KHR,
      *buildGeometryInfo,
      *primitiveCount,
      *sizeInfo
   );

   return .{
      accelerationStructureSize = xx sizeInfo.accelerationStructureSize,
      updateScratchSize = xx sizeInfo.updateScratchSize,
      buildScratchSize = xx sizeInfo.buildScratchSize,
   };
}

CreateBLAS :: #bake_arguments CreateAccelerationStructure(type = VK_ACCELERATION_STRUCTURE_TYPE_BOTTOM_LEVEL_KHR);
CreateTLAS :: #bake_arguments CreateAccelerationStructure(type = VK_ACCELERATION_STRUCTURE_TYPE_TOP_LEVEL_KHR);
CreateAccelerationStructure :: (buffer: u64, size: int, type: VkAccelerationStructureTypeKHR) -> AccelerationStructure {
   assert(buffer != 0);
   assert(size > 0, "size: %", size);

   asCreateInfo: VkAccelerationStructureCreateInfo2KHR = .{
      sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_CREATE_INFO_2_KHR,
      pNext = null,
      createFlags = 0,
      addressRange = .{ address = buffer, size = xx size },
      addressFlags = GPU_MALLOC_ADDRESS_FLAGS,
      type = type,
   };

   outAs: VkAccelerationStructureKHR;
   vkResult := vkCreateAccelerationStructure2KHR(vk.device, *asCreateInfo, null, *outAs);
   assert(vkResult == VK_SUCCESS);

   //
   // i wouldnt have this piece of code if it wasnt for this stupid validation error:
   //    Validation Error: [ VUID-VkResourceDescriptorInfoEXT-type-11483 ] | MessageID = 0xa472cf31
   //    vkWriteResourceDescriptorsEXT(): pResources[0].data.pAddressRange->address is 0xffff800102750300 which is not an address obtained from a currently existing VkAccelerationStructureKHR after a call to vkGetAccelerationStructureDeviceAddressKHR.
   //    The following buffers were found at this address:
   //       VkBuffer 0x400000000040, size: 226880 bytes, range: [0xffff800102750300, 0xffff800102787940)
   //    The Vulkan spec states: If type is VK_DESCRIPTOR_TYPE_PARTITIONED_ACCELERATION_STRUCTURE_NV or VK_DESCRIPTOR_TYPE_ACCELERATION_STRUCTURE_KHR, and data.pAddressRange is not NULL, data.pAddressRange->address must be an acceleration structure address retrieved from a VkAccelerationStructureKHR object via vkGetAccelerationStructureDeviceAddressKHR (https://docs.vulkan.org/spec/latest/chapters/descriptorheaps.html#VUID-VkResourceDescriptorInfoEXT-type-11483)
   //
   // in the docs it says: If the acceleration structure was created with vkCreateAccelerationStructure2KHR, the return value will be the same address as addressRange.address. https://docs.vulkan.org/refpages/latest/refpages/source/vkGetAccelerationStructureDeviceAddressKHR.html
   // so, im just having the call to vkGetAccelerationStructureDeviceAddressKHR here so that validation layer shuts up.
   //
   // https://github.com/KhronosGroup/Vulkan-Docs/issues/2844
   //             - apila, 27/10/26
   //
   {
      asDeviceAddressInfo: VkAccelerationStructureDeviceAddressInfoKHR = .{
         sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_DEVICE_ADDRESS_INFO_KHR,
         pNext = null,
         accelerationStructure = outAs,
      };

      asDeviceAddress := vkGetAccelerationStructureDeviceAddressKHR(vk.device, *asDeviceAddressInfo);
      assert(asDeviceAddress != 0);
      assert(asDeviceAddress == buffer);
   }

   return .{
      accelerationStructure = outAs,
      address = buffer,
      size = size,
      type = type,
   };
}

BuildBLASData :: struct {
   blas:          AccelerationStructure;
   description:   BLASDescription;

   // only used when updating
   source:        AccelerationStructure;
}

// scratchSize is used for batching, multiple blases can be built with a single vkCmdBuildAccelerationStructuresKHR call.
// scratchSize at least must be as large as to hold the largest blas scratch size which the user must query with GetBLASSizes.
BuildBLASes    ::   #bake_arguments BuildOrUpdateBLASes(mode = VK_BUILD_ACCELERATION_STRUCTURE_MODE_BUILD_KHR);
UpdateBLASes   ::   #bake_arguments BuildOrUpdateBLASes(mode = VK_BUILD_ACCELERATION_STRUCTURE_MODE_UPDATE_KHR);
BuildOrUpdateBLASes :: (cmd: *CommandBuffer, blases: [] BuildBLASData, scratch: u64, scratchSize: int, mode: VkBuildAccelerationStructureModeKHR) {
   if (blases.count == 0) {
      return;
   }

   isUpdate := mode == VK_BUILD_ACCELERATION_STRUCTURE_MODE_UPDATE_KHR;

   scratchAlignment := vk.accelerationStructureProperties.minAccelerationStructureScratchOffsetAlignment;
   assert(scratch != 0);
   assert(scratch % scratchAlignment == 0, "scratch: %, alignment: %", scratch, scratchAlignment);

   buildGeometryInfos := NewArray(blases.count, VkAccelerationStructureBuildGeometryInfoKHR,, temp);
   buildRangePointers := NewArray(blases.count, *VkAccelerationStructureBuildRangeInfoKHR,, temp);
   buildScratchSizes  := NewArray(blases.count, int,, temp);

   for * blases {
      geometries := it.description.geometries;
      assert(geometries.count > 0);
      assert(it.blas.type == VK_ACCELERATION_STRUCTURE_TYPE_BOTTOM_LEVEL_KHR, "type: %", it.blas.type);
      assert(!isUpdate || (it.description.flags & VK_BUILD_ACCELERATION_STRUCTURE_ALLOW_UPDATE_BIT_KHR) != 0, "flags: %", it.description.flags);

      geometryInfos := NewArray(geometries.count, VkAccelerationStructureGeometryKHR,, temp);
      buildRangeInfos := NewArray(geometries.count, VkAccelerationStructureBuildRangeInfoKHR,, temp);
      primitiveCounts := NewArray(geometries.count, u32,, temp);

      for geometry, geometryIndex: geometries {
         assert(geometry.vertexCount > 0, "vertexCount: %", geometry.vertexCount);
         assert(geometry.primitiveCount > 0, "primitiveCount: %", geometry.primitiveCount);

         geometryInfos[geometryIndex] = .{
            sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_KHR,
            pNext = null,
            geometryType = VK_GEOMETRY_TYPE_TRIANGLES_KHR,
            flags = ifx geometry.opaque then VK_GEOMETRY_OPAQUE_BIT_KHR else 0,
            geometry.triangles = .{
               sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_TRIANGLES_DATA_KHR,
               pNext = null,
               vertexFormat = geometry.vertexFormat,
               vertexData.deviceAddress = geometry.vertexData,
               vertexStride = xx geometry.vertexStride,
               maxVertex = xx (geometry.vertexCount - 1),
               indexType = geometry.indexType,
               indexData.deviceAddress = geometry.indexData,
               transformData.deviceAddress = geometry.transform,
            }
         };

         buildRangeInfos[geometryIndex] = .{
            primitiveCount = xx geometry.primitiveCount,
            primitiveOffset = 0,
            firstVertex = 0,
            transformOffset = 0,
         };

         primitiveCounts[geometryIndex] = xx geometry.primitiveCount;
      }

      buildGeometryInfos[it_index] = .{
         sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_GEOMETRY_INFO_KHR,
         pNext = null,
         type = VK_ACCELERATION_STRUCTURE_TYPE_BOTTOM_LEVEL_KHR,
         flags = it.description.flags,
         mode = mode,
         srcAccelerationStructure = ifx isUpdate then it.source.accelerationStructure else null,
         dstAccelerationStructure = it.blas.accelerationStructure,
         geometryCount = xx geometryInfos.count,
         pGeometries = geometryInfos.data,
         ppGeometries = null,
         // scratchData.deviceAddress is assigned below while batching
      };

      buildRangePointers[it_index] = buildRangeInfos.data;

      sizes := it.description.sizeCache;

      if (sizes.accelerationStructureSize == 0) {
         sizeInfo: VkAccelerationStructureBuildSizesInfoKHR = .{
            sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_SIZES_INFO_KHR,
            pNext = null,
         };

         vkGetAccelerationStructureBuildSizesKHR(
            vk.device,
            VK_ACCELERATION_STRUCTURE_BUILD_TYPE_DEVICE_KHR,
            *buildGeometryInfos[it_index],
            primitiveCounts.data,
            *sizeInfo
         );

         sizes = .{
            accelerationStructureSize = xx sizeInfo.accelerationStructureSize,
            updateScratchSize = xx sizeInfo.updateScratchSize,
            buildScratchSize = xx sizeInfo.buildScratchSize,
         };

         it.description.sizeCache = sizes;
      }

      assert(it.blas.size >= sizes.accelerationStructureSize, "blas size: %, required: %", it.blas.size, sizes.accelerationStructureSize);
      requiredScratchSize := ifx isUpdate then sizes.updateScratchSize else sizes.buildScratchSize;
      assert(scratchSize >= requiredScratchSize, "scratchSize: %, required: %", scratchSize, requiredScratchSize);

      buildScratchSizes[it_index] = requiredScratchSize;
   }

   // pack as many blases as fit into the scratch buffer into a single vkCmdBuildAccelerationStructuresKHR call.
   // when the scratch is full, flush the batch and put a barrier so the next batch can reuse the scratch memory.
   batchStart := 0;
   scratchOffset := 0;

   for blases {
      if (scratchOffset + buildScratchSizes[it_index] > scratchSize) {
         vkCmdBuildAccelerationStructuresKHR(cmd.cmd, xx (it_index - batchStart), buildGeometryInfos.data + batchStart, buildRangePointers.data + batchStart);

         GpuBarrier(
            cmd,
            VK_PIPELINE_STAGE_2_ACCELERATION_STRUCTURE_BUILD_BIT_KHR,
            VK_PIPELINE_STAGE_2_ACCELERATION_STRUCTURE_BUILD_BIT_KHR
         );

         batchStart = it_index;
         scratchOffset = 0;
      }

      buildGeometryInfos[it_index].scratchData.deviceAddress = scratch + scratchOffset.(u64);
      scratchOffset = Align(scratchOffset + buildScratchSizes[it_index], scratchAlignment.(int));
   }

   vkCmdBuildAccelerationStructuresKHR(cmd.cmd, xx (blases.count - batchStart), buildGeometryInfos.data + batchStart, buildRangePointers.data + batchStart);
}

BLASDescription :: struct {
   geometries: [] TrianglesInfo;
   flags:      VkBuildAccelerationStructureFlagsKHR = VK_BUILD_ACCELERATION_STRUCTURE_PREFER_FAST_TRACE_BIT_KHR;

   // this is not a description. but the size information is needed when you build or update/refit the blas.
   // so im caching it here to avoid a call to the driver.
   sizeCache: AccelerationStructureSizes;
}

AccelerationStructure :: struct {
   accelerationStructure:  VkAccelerationStructureKHR;
   address:                u64;
   size:                   int;
   type:                   VkAccelerationStructureTypeKHR;
}

// can be a submesh too (and usually is), meaning that one instance of this struct doesn't need to contain all the vertices given in the vertexData, vertexCount pair.
TrianglesInfo :: struct {
   vertexFormat:        VkFormat;
   vertexData:          u64;
   vertexCount:         int;
   vertexStride:        int;
   indexType:           VkIndexType;
   indexData:           u64;  // do your offsetting for submeshes here
                              // keep the whole vertices buffer as is
   primitiveCount:      int; // from onwards indexData

   // to flatten the hierarchy.
   // null is valid and means identity matrix.
   transform:           u64; // *VkTransformMatrixKHR
   opaque:              bool = true;
}

DeferGpuFree :: (cmd: *CommandBuffer, buffers: [] u64) #expand {
   array_add(*cmd.toBeFreedArray, .. buffers);
}

DeferGpuFree :: (items: [] ToBeFreedItem) #expand {
   Thread.lock(*vk.toBeFreedQueueLock);
   defer Thread.unlock(*vk.toBeFreedQueueLock);

   for items {
      Enqueue(*vk.toBeFreedQueue, .{ timelineValue = it.timelineValue, buffer = it.buffer });
   }
}

MakeTLASInstance :: (transform: VkTransformMatrixKHR, blasAddress: u64, customIndex: u32, mask: u8, sbtRecordOffset: u32, flags: VkGeometryInstanceFlagsKHR) -> VkAccelerationStructureInstanceKHR #expand {
   assert(customIndex <= 0x00FF_FFFF, "customIndex: %", customIndex); // 24 bits
   assert(sbtRecordOffset <= 0x00FF_FFFF, "sbtRecordOffset: %", sbtRecordOffset); // 24 bits
   assert(flags <= 0xFF, "flags: %", flags); // 8 bits

   return .{
      transform = transform,
      merged_bitfield_24_bits_for_instanceCustomIndex_8_bits_for_mask = customIndex | (mask.(u32) << 24),
      merged_bitfield_24_bits_for_instanceShaderBindingTableRecordOffset_8_bits_for_flags = sbtRecordOffset | (flags.(u32) << 24),
      accelerationStructureReference = blasAddress,
   };
}

BuildTLAS   :: #bake_arguments BuildOrUpdateTLAS(mode = VK_BUILD_ACCELERATION_STRUCTURE_MODE_BUILD_KHR);
UpdateTLAS  :: #bake_arguments BuildOrUpdateTLAS(mode = VK_BUILD_ACCELERATION_STRUCTURE_MODE_UPDATE_KHR);
BuildOrUpdateTLAS :: (cmd: *CommandBuffer, tlas: AccelerationStructure, description: TLASDescription, instances: u64 /* *VkAccelerationStructureInstanceKHR */, instanceCount: int, scratch: u64, mode: VkBuildAccelerationStructureModeKHR) {
   assert(mode == VK_BUILD_ACCELERATION_STRUCTURE_MODE_BUILD_KHR || mode == VK_BUILD_ACCELERATION_STRUCTURE_MODE_UPDATE_KHR, "mode: %", mode);
   isUpdate := mode == VK_BUILD_ACCELERATION_STRUCTURE_MODE_UPDATE_KHR;

   assert(tlas.type == VK_ACCELERATION_STRUCTURE_TYPE_TOP_LEVEL_KHR, "type: %", tlas.type);
   assert(!isUpdate || (description.flags & VK_BUILD_ACCELERATION_STRUCTURE_ALLOW_UPDATE_BIT_KHR) != 0, "flags: %", description.flags);
   assert(instanceCount > 0, "instanceCount: %", instanceCount);
   assert(instanceCount <= description.maxInstances, "instanceCount: %, maxInstances: %", instanceCount, description.maxInstances);

   // instances buffer must be 16 byte aligned
   assert(instances != 0);
   assert(instances % 16 == 0, "instances: %", instances);

   scratchAlignment := vk.accelerationStructureProperties.minAccelerationStructureScratchOffsetAlignment;
   assert(scratch != 0);
   assert(scratch % scratchAlignment == 0, "scratch: %, alignment: %", scratch, scratchAlignment);

   geometryInfo: VkAccelerationStructureGeometryKHR = .{
      sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_KHR,
      pNext = null,
      geometryType = VK_GEOMETRY_TYPE_INSTANCES_KHR,
      flags = 0,
      geometry.instances = .{
         sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_INSTANCES_DATA_KHR,
         pNext = null,
         arrayOfPointers = xx false,
         data.deviceAddress = instances,
      }
   };

   buildGeometryInfo: VkAccelerationStructureBuildGeometryInfoKHR = .{
      sType = VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_GEOMETRY_INFO_KHR,
      pNext = null,
      type = VK_ACCELERATION_STRUCTURE_TYPE_TOP_LEVEL_KHR,
      flags = description.flags,
      mode = mode,
      srcAccelerationStructure = ifx isUpdate then tlas.accelerationStructure else null,
      dstAccelerationStructure = tlas.accelerationStructure,
      geometryCount = 1,
      pGeometries = *geometryInfo,
      ppGeometries = null,
      scratchData.deviceAddress = scratch,
   };

   buildRangeInfo: VkAccelerationStructureBuildRangeInfoKHR = .{
      primitiveCount = xx instanceCount,
      primitiveOffset = 0,
      firstVertex = 0,
      transformOffset = 0,
   };

   buildRangePointers := (*VkAccelerationStructureBuildRangeInfoKHR).[*buildRangeInfo];

   // wait for the blas builds recorded before this in the same command buffer
   GpuBarrier(
      cmd,
      VK_PIPELINE_STAGE_2_ACCELERATION_STRUCTURE_BUILD_BIT_KHR,
      VK_PIPELINE_STAGE_2_ACCELERATION_STRUCTURE_BUILD_BIT_KHR
   );

   vkCmdBuildAccelerationStructuresKHR(cmd.cmd, 1, *buildGeometryInfo, buildRangePointers.data);
}

RayTracingPipeline :: struct {
   pipeline:           VkPipeline;
   shaderGroupCount:   int;
   raygenCount:        int;
   missCount:          int;
   hitGroupCount:      int;

   sbtGpu:             u64;
   sbtSize:            int;

   raygenRegion:       VkStridedDeviceAddressRegionKHR;
   missRegion:         VkStridedDeviceAddressRegionKHR;
   hitRegion:          VkStridedDeviceAddressRegionKHR;
   callableRegion:     VkStridedDeviceAddressRegionKHR;
}

RayHitGroup :: struct {
   closestHit:    [] u8;
   anyHit:        [] u8;
   intersection:  [] u8;
}

// i think if i need the inline sbt data then idk what to do. i can get the sizes and shit here maybe and then
// create a function that lets the user to write to it given the indices and group type (raygen, miss, hit).
//
// i am assuming i would do sbt generation here and store the necessary data in the returned struct.
//
//       - apila, 26/06/26
//
// maxRecursionDepth: you know the shaders you have written. ideally it is 1, you only call traceRayEXT inside the raygen shader in a loop.
//    can be part of dynamic state. but i dont think it makes sense because from the static program you can tell what the maximum is.
//    you gain zero information about this from the time you create the pipeline and you start to record commands. so i think better specify this at the creation time than at recording time.
// This currently maps one acceleration structure declared as
// `layout(set = 0, binding = 0) uniform accelerationStructureEXT ...` in every
// raygen shader.  It deliberately avoids a shader-side ResourceHeapEXT load of
// the acceleration structure while still sourcing its descriptor from the
// resource heap.
CreateRayTracingPipeline :: (raygens: [][] u8, misses: [][] u8, hitGroups: [] RayHitGroup, maxRecursionDepth: int) -> RayTracingPipeline {
   assert(raygens.count > 0, "raygens.count: %", raygens.count);
   assert(maxRecursionDepth > 0, "maxRecursionDepth: %", maxRecursionDepth);

   stageCount := raygens.count + misses.count;
   for hitGroups {
      if (it.closestHit.count != 0) stageCount += 1;
      if (it.anyHit.count != 0) stageCount += 1;
      if (it.intersection.count != 0) stageCount += 1;
   }

   groupCount := raygens.count + misses.count + hitGroups.count;

   stages := NewArray(stageCount, VkPipelineShaderStageCreateInfo,, temp);
   shaderModules := NewArray(stageCount, VkShaderModule,, temp);
   groups := NewArray(groupCount, VkRayTracingShaderGroupCreateInfoKHR,, temp);

   shaderStageIndex := 0;
   groupIndex := 0;

   for raygens {
      moduleCreateInfo: VkShaderModuleCreateInfo = .{
         sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO,
         pNext = null,
         flags = 0,
         codeSize = xx it.count,
         pCode = it.data.(*u32),
      };

      vkResult := vkCreateShaderModule(vk.device, *moduleCreateInfo, null, *shaderModules[shaderStageIndex]);
      assert(vkResult == VK_SUCCESS, "vkResult: %", vkResult);

      stages[shaderStageIndex] = .{
         sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO,
         pNext = null,
         flags = 0,
         stage = VK_SHADER_STAGE_RAYGEN_BIT_KHR,
         module = shaderModules[shaderStageIndex],
         pName = "ApilaRgen\0",
         pSpecializationInfo = null,
      };

      groups[groupIndex] = .{
         sType = VK_STRUCTURE_TYPE_RAY_TRACING_SHADER_GROUP_CREATE_INFO_KHR,
         pNext = null,
         type = VK_RAY_TRACING_SHADER_GROUP_TYPE_GENERAL_KHR,
         generalShader = xx shaderStageIndex,
         closestHitShader = VK_SHADER_UNUSED_KHR,
         anyHitShader = VK_SHADER_UNUSED_KHR,
         intersectionShader = VK_SHADER_UNUSED_KHR,
         pShaderGroupCaptureReplayHandle = null,
      };

      shaderStageIndex += 1;
      groupIndex += 1;
   }

   for misses {
      moduleCreateInfo: VkShaderModuleCreateInfo = .{
         sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO,
         pNext = null,
         flags = 0,
         codeSize = xx it.count,
         pCode = it.data.(*u32),
      };

      vkResult := vkCreateShaderModule(vk.device, *moduleCreateInfo, null, *shaderModules[shaderStageIndex]);
      assert(vkResult == VK_SUCCESS, "vkResult: %", vkResult);

      stages[shaderStageIndex] = .{
         sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO,
         pNext = null,
         flags = 0,
         stage = VK_SHADER_STAGE_MISS_BIT_KHR,
         module = shaderModules[shaderStageIndex],
         pName = "ApilaRmiss\0",
         pSpecializationInfo = null,
      };

      groups[groupIndex] = .{
         sType = VK_STRUCTURE_TYPE_RAY_TRACING_SHADER_GROUP_CREATE_INFO_KHR,
         pNext = null,
         type = VK_RAY_TRACING_SHADER_GROUP_TYPE_GENERAL_KHR,
         generalShader = xx shaderStageIndex,
         closestHitShader = VK_SHADER_UNUSED_KHR,
         anyHitShader = VK_SHADER_UNUSED_KHR,
         intersectionShader = VK_SHADER_UNUSED_KHR,
         pShaderGroupCaptureReplayHandle = null,
      };

      shaderStageIndex += 1;
      groupIndex += 1;
   }

   for hitGroups {
      assert(it.closestHit.count != 0 || it.anyHit.count != 0 || it.intersection.count != 0, "at least one must be specified");

      hitGroupInfo: VkRayTracingShaderGroupCreateInfoKHR = .{
         sType = VK_STRUCTURE_TYPE_RAY_TRACING_SHADER_GROUP_CREATE_INFO_KHR,
         pNext = null,
         type = ifx it.intersection.count != 0 then VK_RAY_TRACING_SHADER_GROUP_TYPE_PROCEDURAL_HIT_GROUP_KHR else VK_RAY_TRACING_SHADER_GROUP_TYPE_TRIANGLES_HIT_GROUP_KHR,
         generalShader = VK_SHADER_UNUSED_KHR,
         closestHitShader = VK_SHADER_UNUSED_KHR,
         anyHitShader = VK_SHADER_UNUSED_KHR,
         intersectionShader = VK_SHADER_UNUSED_KHR,
         pShaderGroupCaptureReplayHandle = null,
      };

      if (it.closestHit.count != 0) {
         moduleCreateInfo: VkShaderModuleCreateInfo = .{
            sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO,
            pNext = null,
            flags = 0,
            codeSize = xx it.closestHit.count,
            pCode = it.closestHit.data.(*u32),
         };

         vkResult := vkCreateShaderModule(vk.device, *moduleCreateInfo, null, *shaderModules[shaderStageIndex]);
         assert(vkResult == VK_SUCCESS, "vkResult: %", vkResult);

         stages[shaderStageIndex] = .{
            sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO,
            pNext = null,
            flags = 0,
            stage = VK_SHADER_STAGE_CLOSEST_HIT_BIT_KHR,
            module = shaderModules[shaderStageIndex],
            pName = "ApilaRchit\0",
            pSpecializationInfo = null,
         };

         hitGroupInfo.closestHitShader = xx shaderStageIndex;
         shaderStageIndex += 1;
      }

      if (it.anyHit.count != 0) {
         moduleCreateInfo: VkShaderModuleCreateInfo = .{
            sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO,
            pNext = null,
            flags = 0,
            codeSize = xx it.anyHit.count,
            pCode = it.anyHit.data.(*u32),
         };

         vkResult := vkCreateShaderModule(vk.device, *moduleCreateInfo, null, *shaderModules[shaderStageIndex]);
         assert(vkResult == VK_SUCCESS, "vkResult: %", vkResult);

         stages[shaderStageIndex] = .{
            sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO,
            pNext = null,
            flags = 0,
            stage = VK_SHADER_STAGE_ANY_HIT_BIT_KHR,
            module = shaderModules[shaderStageIndex],
            pName = "ApilaRahit\0",
            pSpecializationInfo = null,
         };

         hitGroupInfo.anyHitShader = xx shaderStageIndex;
         shaderStageIndex += 1;
      }

      if (it.intersection.count != 0) {
         moduleCreateInfo: VkShaderModuleCreateInfo = .{
            sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO,
            pNext = null,
            flags = 0,
            codeSize = xx it.intersection.count,
            pCode = it.intersection.data.(*u32),
         };

         vkResult := vkCreateShaderModule(vk.device, *moduleCreateInfo, null, *shaderModules[shaderStageIndex]);
         assert(vkResult == VK_SUCCESS, "vkResult: %", vkResult);

         stages[shaderStageIndex] = .{
            sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO,
            pNext = null,
            flags = 0,
            stage = VK_SHADER_STAGE_INTERSECTION_BIT_KHR,
            module = shaderModules[shaderStageIndex],
            pName = "ApilaRint\0",
            pSpecializationInfo = null,
         };

         hitGroupInfo.intersectionShader = xx shaderStageIndex;
         shaderStageIndex += 1;
      }

      groups[groupIndex] = hitGroupInfo;
      groupIndex += 1;
   }

   pipelineCreateFlags2CreateInfo: VkPipelineCreateFlags2CreateInfo = .{
      sType = VK_STRUCTURE_TYPE_PIPELINE_CREATE_FLAGS_2_CREATE_INFO,
      pNext = null,
      flags = VK_PIPELINE_CREATE_2_DESCRIPTOR_HEAP_BIT_EXT
   };

   pipelineCreateInfo: VkRayTracingPipelineCreateInfoKHR = .{
      sType = VK_STRUCTURE_TYPE_RAY_TRACING_PIPELINE_CREATE_INFO_KHR,
      pNext = *pipelineCreateFlags2CreateInfo,
      flags = 0,
      stageCount = xx stages.count,
      pStages = stages.data,
      groupCount = xx groups.count,
      pGroups = groups.data,
      maxPipelineRayRecursionDepth = xx maxRecursionDepth,
      pLibraryInfo = null,
      pLibraryInterface = null,
      pDynamicState = null,
      layout = null, // VK_PIPELINE_CREATE_2_DESCRIPTOR_HEAP_BIT_EXT
      basePipelineHandle = null,
      basePipelineIndex = -1,
   };

   pipeline: VkPipeline;
   vkResult := vkCreateRayTracingPipelinesKHR(vk.device, null, null, 1, *pipelineCreateInfo, null, *pipeline);
   assert(vkResult == VK_SUCCESS, "vkResult: %", vkResult);

   for shaderModules {
      vkDestroyShaderModule(vk.device, it, null);
   }

   shaderGroupHandleSize := vk.rayTracingPipelineProperties.shaderGroupHandleSize;
   shaderGroupHandleAlignment := vk.rayTracingPipelineProperties.shaderGroupHandleAlignment;
   shaderGroupBaseAlignment := vk.rayTracingPipelineProperties.shaderGroupBaseAlignment;

   handleStride := Align(shaderGroupHandleSize, shaderGroupHandleAlignment);
   raygenRecordStride := Align(handleStride, shaderGroupBaseAlignment);
   missRecordStride := handleStride;
   hitRecordStride := handleStride;

   raygenRegionSize := raygens.count * raygenRecordStride;
   missRegionSize := Align(misses.count * missRecordStride, shaderGroupBaseAlignment);
   hitRegionSize := Align(hitGroups.count * hitRecordStride, shaderGroupBaseAlignment);

   raygenRegionOffset := 0;
   missRegionOffset := Align(raygenRegionOffset + raygenRegionSize, shaderGroupBaseAlignment);
   hitRegionOffset := Align(missRegionOffset + missRegionSize, shaderGroupBaseAlignment);
   callableRegionOffset := Align(hitRegionOffset + hitRegionSize, shaderGroupBaseAlignment);
   callableRegionSize := 0;
   sbtSize := callableRegionOffset + callableRegionSize;

   sbtGpu, sbtCpuUntyped := GpuMalloc(sbtSize, shaderGroupBaseAlignment, debugName = "ray tracing sbt");
   sbtCpu := sbtCpuUntyped.(*u8);
   assert(sbtGpu != 0);

   handleStorage := NewArray(groups.count * shaderGroupHandleSize, u8,, temp);
   vkResult = vkGetRayTracingShaderGroupHandlesKHR(vk.device, pipeline, 0, xx groups.count, xx handleStorage.count, handleStorage.data);
   assert(vkResult == VK_SUCCESS, "vkResult: %", vkResult);

   // memcpy(sbtCpu, handleStorage.data, handleStorage.count * size_of(type_of(handleStorage[0])));

   for 0..raygens.count - 1 {
      dst := sbtCpu + (raygenRegionOffset + (it * raygenRecordStride));
      src := handleStorage.data + (it * shaderGroupHandleSize);
      memcpy(dst, src, shaderGroupHandleSize);
   }

   missGroupStart := raygens.count;
   for 0..misses.count - 1 {
      dst := sbtCpu + (missRegionOffset + (it * missRecordStride));
      src := handleStorage.data + ((missGroupStart + it) * shaderGroupHandleSize);
      memcpy(dst, src, shaderGroupHandleSize);
   }

   hitGroupStart := raygens.count + misses.count;
   for 0..hitGroups.count - 1 {
      dst := sbtCpu + (hitRegionOffset + (it * hitRecordStride));
      src := handleStorage.data + ((hitGroupStart + it) * shaderGroupHandleSize);
      memcpy(dst, src, shaderGroupHandleSize);
   }

   raygenRegion: VkStridedDeviceAddressRegionKHR = .{
      deviceAddress = sbtGpu + raygenRegionOffset.(u64),
      stride = xx raygenRecordStride,
      size = xx raygenRegionSize,
   };

   missRegion: VkStridedDeviceAddressRegionKHR = .{
      deviceAddress = ifx misses.count == 0 then 0 else sbtGpu + missRegionOffset.(u64),
      stride = xx missRecordStride,
      size = xx missRegionSize,
   };

   hitRegion: VkStridedDeviceAddressRegionKHR = .{
      deviceAddress = ifx hitGroups.count == 0 then 0 else sbtGpu + hitRegionOffset.(u64),
      stride = xx hitRecordStride,
      size = xx hitRegionSize,
   };

   callableRegion: VkStridedDeviceAddressRegionKHR = .{
      deviceAddress = 0,
      stride = 0,
      size = 0,
   };

   return .{
      pipeline = pipeline,
      shaderGroupCount = groups.count,
      raygenCount = raygens.count,
      missCount = misses.count,
      hitGroupCount = hitGroups.count,
      sbtGpu = sbtGpu,
      sbtSize = sbtSize,
      raygenRegion = raygenRegion,
      missRegion = missRegion,
      hitRegion = hitRegion,
      callableRegion = callableRegion,
   };
}

BindRayTracingPipeline :: (cmd: *CommandBuffer, pipeline: RayTracingPipeline) {
   assert(pipeline.pipeline != null);
   vkCmdBindPipeline(cmd.cmd, VK_PIPELINE_BIND_POINT_RAY_TRACING_KHR, pipeline.pipeline);
}

// raygenIndex: index of the raygen given to CreateRayTracingPipeline. this function then calculates the address in the sbt.
TraceRays :: (cmd: *CommandBuffer, pipeline: RayTracingPipeline, raygenIndex: int, x: u32, y: u32, z: u32, rgenDataPointer: u64, rchitDataPointer: u64, rmissDataPointer: u64, rahitDataPointer: u64, rintDataPointer: u64, rcallDataPointer: u64) {
   assert(raygenIndex >= 0, "raygenIndex: %", raygenIndex);
   assert(raygenIndex < pipeline.raygenCount, "raygenIndex: %, pipeline.raygenCount: %", raygenIndex, pipeline.raygenCount);

   selectedRaygenRegion := pipeline.raygenRegion;
   selectedRaygenRegion.deviceAddress += raygenIndex.(u64) * selectedRaygenRegion.stride;
   selectedRaygenRegion.size = selectedRaygenRegion.stride;

   // this must match RtxPipelinePushData in ApilaSpirv.
   //          - apila, 08/10/26
   data := u64.[
      rgenDataPointer,
      rchitDataPointer,
      rmissDataPointer,
      rahitDataPointer,
      rintDataPointer,
      rcallDataPointer
   ];

   pushDataInfo: VkPushDataInfoEXT = .{
      sType = VK_STRUCTURE_TYPE_PUSH_DATA_INFO_EXT,
      pNext = null,
      offset = 0,
      data = .{ data.data, data.count * size_of(u64) }
   };

   vkCmdPushDataEXT(cmd.cmd, *pushDataInfo);

   GpuBarrier(
      cmd,
      VK_PIPELINE_STAGE_2_ACCELERATION_STRUCTURE_BUILD_BIT_KHR,
      VK_PIPELINE_STAGE_2_RAY_TRACING_SHADER_BIT_KHR
   );

   vkCmdTraceRaysKHR(
      cmd.cmd,
      *selectedRaygenRegion,
      *pipeline.missRegion,
      *pipeline.hitRegion,
      *pipeline.callableRegion,
      x,
      y,
      z
   );
}

DestroyAccelerationStructure :: (as: AccelerationStructure) {
   if (as.accelerationStructure != null) {
      vkDestroyAccelerationStructureKHR(vk.device, as.accelerationStructure, null);
   }

   if (as.address != 0) {
      GpuFree(as.address);
   }
}

DestroyRayTracingPipeline :: (pipeline: RayTracingPipeline) {
   if (pipeline.pipeline != null) {
      vkDestroyPipeline(vk.device, pipeline.pipeline, null);
   }

   if (pipeline.sbtGpu != 0) {
      GpuFree(pipeline.sbtGpu);
   }
}

alignof :: ($T: Type) -> s64 #expand {
    return #run -> s64 {
        info := type_info(struct{ p: u8; t: T; });
        return info.members[1].offset_in_bytes;
    };
}

Align :: (value: $T, alignment: T) -> T #modify {
   ti := cast(*Type_Info) T;
   return ti.type == .INTEGER, "T should be an integer lil pup";
}{
   return (value + alignment - 1) & ~(alignment - 1);
}

GpuNew :: ($T: Type, type: MemoryType = .Default, debugName := "") -> gpu: u64, cpu: *T {
   gpu, cpu := GpuMalloc(size_of(T), alignof(T), type, debugName);

   cpuTyped: *T;
   cpuTyped = cpu;

   return gpu, cpuTyped;
}

GpuNewArray :: ($T: Type, count: int, type: MemoryType = .Default, debugName := "") -> gpu: u64, cpu: [] T {
   gpu, cpu := GpuMalloc(size_of(T) * count, alignof(T), type, debugName);

   cpuArray: [] T;
   cpuArray.count = count;
   cpuArray.data = cpu;

   return gpu, cpuArray;
}

// workgroup counts for DispatchComputeIndirect and DispatchMeshIndirect.
// same layout as VkDispatchIndirectCommand and VkDrawMeshTasksIndirectCommandEXT.
IndirectDispatchArguments :: struct {
   x, y, z: u32;
}

// VK_KHR_device_address_commands flags for addresses that point into a GpuMalloc buffer.
// GpuMalloc buffers are never sparse and always have VK_BUFFER_USAGE_STORAGE_BUFFER_BIT
GPU_MALLOC_ADDRESS_FLAGS :: VK_ADDRESS_COMMAND_FULLY_BOUND_BIT_KHR | VK_ADDRESS_COMMAND_STORAGE_BUFFER_USAGE_BIT_KHR;

// vma does auto alignment for idk some stuff but not for descriptor heaps
// so you better specify the alignment when creating a descriptor heap
GpuMalloc :: (size: int, alignment: int, type: MemoryType = .Default, debugName := "", $IS_DESCRIPTOR_HEAP := false) -> gpu: u64, cpu: *void {
   memoryPropertyFlags: VkMemoryPropertyFlags;
   memoryUsage: VmaMemoryUsage;

   if #complete type == {
      case .Default; {
         memoryUsage = .CPU_TO_GPU;
         memoryPropertyFlags = VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT;
      }

      case .Gpu; {
         memoryUsage = .GPU_ONLY;
         memoryPropertyFlags = VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT;
      }

      case .Readback; {
         memoryUsage = .GPU_TO_CPU;
         memoryPropertyFlags = VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT | VK_MEMORY_PROPERTY_HOST_CACHED_BIT;
      }
   }

   bufferCreateInfo: VkBufferCreateInfo = .{
      sType = VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO,
      pNext = null,
      size = xx size,
      usage =  VK_BUFFER_USAGE_SHADER_DEVICE_ADDRESS_BIT |
               VK_BUFFER_USAGE_TRANSFER_SRC_BIT |
               VK_BUFFER_USAGE_TRANSFER_DST_BIT |
               VK_BUFFER_USAGE_STORAGE_BUFFER_BIT |
               VK_BUFFER_USAGE_INDIRECT_BUFFER_BIT |
               VK_BUFFER_USAGE_ACCELERATION_STRUCTURE_STORAGE_BIT_KHR |
               VK_BUFFER_USAGE_ACCELERATION_STRUCTURE_BUILD_INPUT_READ_ONLY_BIT_KHR |
               VK_BUFFER_USAGE_SHADER_BINDING_TABLE_BIT_KHR,
      sharingMode = VK_SHARING_MODE_EXCLUSIVE, // only one queue family can use this buffer at a time.
   };

   // maybe a little word about usage flags:
   // i used to have boolean flags similar to IS_DESCRIPTOR_HEAP, for other stuff too (IS_SBT, IS_GEOMETRY, IS_ACCELERATION_STRUCTURE)
   // i benchmarked and whether you enable it always or just for the necessary buffers makes absolutely no difference in performance (in radv, nvidia might be different idk)
   // so i decided to drop this to make the api cleaner. i kept the IS_DESCRIPTOR_HEAP because if you enable it on a random buffer it crashes the radv with the following message:
   //    radv/amdgpu: The CS has been cancelled because the context is lost. This context is guilty of a hard recovery.
   // i have no idea what that means. i didnt try to investigate when it crashes, what is the exact cause, i dont really care. also descriptor heap is always managed by the library not by the user
   // so it is nice the user will never need to set flags again
   //       - apila, 03/11/26
   #if (IS_DESCRIPTOR_HEAP) {
      bufferCreateInfo.usage |= VK_BUFFER_USAGE_DESCRIPTOR_HEAP_BIT_EXT;
   }

   allocationCreateInfo: VmaAllocationCreateInfo = .{
      flags = ifx type == .Gpu then 0 else VmaAllocationCreateFlagBits.MAPPED_BIT.(u32),
      usage = memoryUsage,
      requiredFlags = memoryPropertyFlags,
      minAlignment = xx alignment,
   };

   outBuffer: VkBuffer;
   outVmaAllocation: VmaAllocation;
   outVmaAllocationInfo: VmaAllocationInfo;
   vkResult := vmaCreateBuffer(vk.vmaAllocator, *bufferCreateInfo, *allocationCreateInfo, *outBuffer, *outVmaAllocation, *outVmaAllocationInfo);
   if (vkResult != VK_SUCCESS) {
      return 0, null;
   }

   if (debugName.count != 0) {
      vkResult = VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_BUFFER, xx outBuffer, tprint("%[Buffer]", debugName));
      assert(vkResult == VK_SUCCESS);
      vkResult = VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_DEVICE_MEMORY, xx outVmaAllocationInfo.deviceMemory, tprint("% [Device Memory]", debugName));
      assert(vkResult == VK_SUCCESS);
   }

   addressInfo: VkBufferDeviceAddressInfo = .{
      sType = VK_STRUCTURE_TYPE_BUFFER_DEVICE_ADDRESS_INFO,
      pNext = null,
      buffer = outBuffer,
   };

   gpuPointer := vkGetBufferDeviceAddress(vk.device, *addressInfo);
   if gpuPointer == 0 {
       vmaDestroyBuffer(vk.vmaAllocator, outBuffer, outVmaAllocation);
       return 0, null;
   }

   cpuPointer := ifx type == .Gpu then null else outVmaAllocationInfo.pMappedData;

   Thread.lock(*vk.gpuPointerToAllocationInfosMutex);
   table_add(*vk.gpuPointerToAllocationInfos, gpuPointer, .{ outBuffer, outVmaAllocation });
   Thread.unlock(*vk.gpuPointerToAllocationInfosMutex);

   return gpuPointer, cpuPointer;
}

GpuFree :: (gpuPointer: u64) {
   Thread.lock(*vk.gpuPointerToAllocationInfosMutex);
   ok, allocationInfo := table_remove(*vk.gpuPointerToAllocationInfos, gpuPointer);
   Thread.unlock(*vk.gpuPointerToAllocationInfosMutex);

   assert(ok, "you freed without malloc! gpuPointer: %", gpuPointer);

   vmaDestroyBuffer(vk.vmaAllocator, allocationInfo.buffer, allocationInfo.allocation);
}

// you can use memset instead if the buffer is cpu visible
// size is in bytes
GpuMemset :: (cmd: *CommandBuffer, destination: u64, value: u32, size: int) {
   assert(destination != 0);
   assert(destination % 4 == 0, "destination: %", destination); // spec requirement
   assert(size > 0, "size: %", size);
   assert(size % 4 == 0, "size: %", size); // spec requirement

   range: VkDeviceAddressRangeKHR = .{ address = destination, size = xx size };

   vkCmdFillMemoryKHR(cmd.cmd, *range, GPU_MALLOC_ADDRESS_FLAGS, value);
}

// you can use memcpy instead if the buffers are cpu visible.
GpuMemcpy :: (cmd: *CommandBuffer, source: u64, destination: u64, size: int) {
   region: VkDeviceMemoryCopyKHR = .{
      sType = VK_STRUCTURE_TYPE_DEVICE_MEMORY_COPY_KHR,
      pNext = null,
      srcRange = .{ address = source, size = xx size },
      srcFlags = GPU_MALLOC_ADDRESS_FLAGS,
      dstRange = .{ address = destination, size = xx size },
      dstFlags = GPU_MALLOC_ADDRESS_FLAGS,
   };

   copyInfo: VkCopyDeviceMemoryInfoKHR = .{
      sType = VK_STRUCTURE_TYPE_COPY_DEVICE_MEMORY_INFO_KHR,
      pNext = null,
      regionCount = 1,
      pRegions = *region,
   };

   vkCmdCopyMemoryKHR(cmd.cmd, *copyInfo);
}

// writes the gpu clock as a u64 tick count to destination once all the previously submitted work on the queue is done.
// the value lands in destination when cmd finishes executing (the copy happens at the end of cmd in Submit).
// can be called inside a render pass.
// timestamps from different command buffers are comparable. use GpuTicksToMilliseconds on the difference of two timestamps.
GpuTimestamp :: (cmd: *CommandBuffer, destination: u64) {
   assert(destination != 0);
   assert(destination % size_of(u64) == 0, "destination: %", destination); // spec requirement for VK_QUERY_RESULT_64_BIT
   assert(cmd.timestampDestinations.count < MAX_TIMESTAMPS_PER_COMMAND_BUFFER, "too many timestamps in one command buffer, max: %", MAX_TIMESTAMPS_PER_COMMAND_BUFFER);

   if (cmd.timestampQueryPool == null) {
      createInfo: VkQueryPoolCreateInfo = .{
         sType = VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO,
         pNext = null,
         queryType = VK_QUERY_TYPE_TIMESTAMP,
         queryCount = MAX_TIMESTAMPS_PER_COMMAND_BUFFER,
      };

      vkResult := vkCreateQueryPool(vk.device, *createInfo, null, *cmd.timestampQueryPool);
      assert(vkResult == VK_SUCCESS);
      vkResetQueryPool(vk.device, cmd.timestampQueryPool, 0, MAX_TIMESTAMPS_PER_COMMAND_BUFFER);
   }

   query := cmd.timestampDestinations.count.(u32);
   array_add(*cmd.timestampDestinations, destination);

   vkCmdWriteTimestamp2(cmd.cmd, VK_PIPELINE_STAGE_2_ALL_COMMANDS_BIT, cmd.timestampQueryPool, query);
}

// ticks is the difference of two values written by GpuTimestamp
GpuTicksToMilliseconds :: (ticks: u64) -> float {
   mask := ifx vk.timestampValidBits >= 64 then U64_MAX else ((1).(u64) << vk.timestampValidBits) - 1;
   return (ticks & mask).(float) * vk.timestampPeriod / 1_000_000.0;
}

// called from Submit. copies the timestamps to their destinations, has to be outside of a render pass.
// done at the end of the command buffer and not in GpuTimestamp because WAIT_BIT would stall the gpu in the middle of the work being measured.
CopyTimestampsToDestinations :: (cmd: *CommandBuffer) {
   if (cmd.timestampDestinations.count == 0) {
      return;
   }

   // one copy per run of consecutive destinations
   // each result is a u64 because of VK_QUERY_RESULT_64_BIT
   runStart := 0;
   for 1..cmd.timestampDestinations.count {
      if (it < cmd.timestampDestinations.count && cmd.timestampDestinations[it] == cmd.timestampDestinations[it - 1] + size_of(u64)) {
         continue;
      }

      runCount := it - runStart;
      range: VkStridedDeviceAddressRangeKHR = .{
         address = cmd.timestampDestinations[runStart],
         size = xx (runCount * size_of(u64)),
         stride = size_of(u64),
      };

      vkCmdCopyQueryPoolResultsToMemoryKHR(
         cmd.cmd,
         cmd.timestampQueryPool,
         xx runStart,
         xx runCount,
         *range,
         GPU_MALLOC_ADDRESS_FLAGS,
         VK_QUERY_RESULT_64_BIT | VK_QUERY_RESULT_WAIT_BIT
      );

      runStart = it;
   }

   // waiting on a fence doesnt make device writes visible to the host
   GpuBarrier(cmd, VK_PIPELINE_STAGE_2_TRANSFER_BIT, VK_PIPELINE_STAGE_2_HOST_BIT);
}

CreateMeshletPipeline :: (taskSpirv: [] u8,
                          meshSpirv: [] u8,
                          fragmentSpirv: [] u8,
                          debugName := "",
                          taskEntryPointName := "ApilaTS",
                          meshEntryPointName := "ApilaMS",
                          fragmentEntryPointName := "ApilaFS") -> MeshletPipeline {
   STAGE_COUNT :: 3;
   createInfos: [STAGE_COUNT] VkShaderCreateInfoEXT = .[
      // task
      .{
         sType = VK_STRUCTURE_TYPE_SHADER_CREATE_INFO_EXT,
         pNext = null,
         flags = VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT | VK_SHADER_CREATE_LINK_STAGE_BIT_EXT,
         stage = VK_SHADER_STAGE_TASK_BIT_EXT,
         nextStage = VK_SHADER_STAGE_MESH_BIT_EXT,
         codeType = VK_SHADER_CODE_TYPE_SPIRV_EXT,
         codeSize = xx taskSpirv.count,
         pCode = taskSpirv.data,
         pName = to_c_string(taskEntryPointName,, temp),
         setLayoutCount = 0, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         pSetLayouts = null, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         pushConstantRangeCount = 0, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         pPushConstantRanges = null, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         // pSpecializationInfo = // might use this in the future Clueless
      },

      // mesh
      .{
         sType = VK_STRUCTURE_TYPE_SHADER_CREATE_INFO_EXT,
         pNext = null,
         flags = VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT | VK_SHADER_CREATE_LINK_STAGE_BIT_EXT | (ifx taskSpirv.count == 0 then VK_SHADER_CREATE_NO_TASK_SHADER_BIT_EXT else 0),
         stage = VK_SHADER_STAGE_MESH_BIT_EXT,
         nextStage = VK_SHADER_STAGE_FRAGMENT_BIT,
         codeType = VK_SHADER_CODE_TYPE_SPIRV_EXT,
         codeSize = xx meshSpirv.count,
         pCode = meshSpirv.data,
         pName = to_c_string(meshEntryPointName,, temp),
         setLayoutCount = 0, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         pSetLayouts = null, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         pushConstantRangeCount = 0, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         pPushConstantRanges = null, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         // pSpecializationInfo = // might use this in the future Clueless
      },

      // fragment
      .{
         sType = VK_STRUCTURE_TYPE_SHADER_CREATE_INFO_EXT,
         pNext = null,
         flags = VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT | VK_SHADER_CREATE_LINK_STAGE_BIT_EXT,
         stage = VK_SHADER_STAGE_FRAGMENT_BIT,
         nextStage = 0,
         codeType = VK_SHADER_CODE_TYPE_SPIRV_EXT,
         codeSize = xx fragmentSpirv.count,
         pCode = fragmentSpirv.data,
         pName = to_c_string(fragmentEntryPointName,, temp),
         setLayoutCount = 0, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         pSetLayouts = null, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         pushConstantRangeCount = 0, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         pPushConstantRanges = null, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
         // pSpecializationInfo = // might use this in the future Clueless
      }
   ];

   // [0] = task, [1] = mesh, [2] = fragment
   outShaders: [STAGE_COUNT] VkShaderEXT;

   shaderCount: u32 = xx ifx taskSpirv.count == 0 then 2 else 3;
   offset := ifx shaderCount == 3 then 0 else 1;
   vkResult := vkCreateShadersEXT(vk.device, shaderCount, createInfos.data + offset, null, outShaders.data + offset);
   assert(vkResult == VK_SUCCESS);

   if (debugName.count != 0) {
      if (taskSpirv.count != 0) {
         vkResult = VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_SHADER_EXT, xx outShaders[0], tprint("%[task]", debugName));
         assert(vkResult == VK_SUCCESS);
      }

      vkResult = VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_SHADER_EXT, xx outShaders[1], tprint("%[mesh]", debugName));
      assert(vkResult == VK_SUCCESS);

      vkResult = VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_SHADER_EXT, xx outShaders[2], tprint("%[fragment]", debugName));
      assert(vkResult == VK_SUCCESS);
   }

   return .{
      outShaders[0],
      outShaders[1],
      outShaders[2]
   };
}

WaitDevice :: () {
   result := vkDeviceWaitIdle(vk.device);
   assert(result == VK_SUCCESS, "result: %", result);
}

// semaphoes must be timeline semaphores.
WaitSemaphores :: (semaphores: ..Semaphore, waitAll := true, timeoutNanoseconds: u64 = U64_MAX) -> bool {
   if (semaphores.count == 0) {
      return true; // vulkan requires semaphoreCount > 0
   }

   handles := NewArray(semaphores.count, VkSemaphore,, temp);
   values := NewArray(semaphores.count, u64,, temp);
   for semaphores {
      handles[it_index] = it.semaphore;
      values[it_index] = it.value;
   }

   waitInfo: VkSemaphoreWaitInfo = .{
      sType = VK_STRUCTURE_TYPE_SEMAPHORE_WAIT_INFO,
      pNext = null,
      flags = ifx waitAll then 0 else VK_SEMAPHORE_WAIT_ANY_BIT,
      semaphoreCount = xx semaphores.count,
      pSemaphores = handles.data,
      pValues = values.data,
   };

   vkResult := vkWaitSemaphores(vk.device, *waitInfo, timeoutNanoseconds);
   assert(vkResult == VK_SUCCESS || vkResult == VK_TIMEOUT, "vkResult: %", vkResult);
   return vkResult == VK_SUCCESS;
}

DestroyMeshletPipeline :: (using pipeline: MeshletPipeline) {
   if (task != null) {
      vkDestroyShaderEXT(vk.device, task, null);
   }

   vkDestroyShaderEXT(vk.device, mesh, null);
   vkDestroyShaderEXT(vk.device, fragment, null);
}

CreateComputePipeline :: (spirv: [] u8, debugName := "", entryPointName := "ApilaCS") -> ComputePipeline {
   createInfo: VkShaderCreateInfoEXT = .{
      sType = VK_STRUCTURE_TYPE_SHADER_CREATE_INFO_EXT,
      pNext = null,
      flags = VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT,
      stage = VK_SHADER_STAGE_COMPUTE_BIT,
      nextStage = 0,
      codeType = VK_SHADER_CODE_TYPE_SPIRV_EXT,
      codeSize = xx spirv.count,
      pCode = spirv.data,
      pName = to_c_string(entryPointName,, temp),
      setLayoutCount = 0, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
      pSetLayouts = null, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
      pushConstantRangeCount = 0, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
      pPushConstantRanges = null, // VK_SHADER_CREATE_DESCRIPTOR_HEAP_BIT_EXT
   };

   compute: VkShaderEXT;
   vkResult := vkCreateShadersEXT(vk.device, 1, *createInfo, null, *compute);
   assert(vkResult == VK_SUCCESS, "vkResult: %", vkResult);

   if (debugName.count != 0) {
      vkResult = VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_SHADER_EXT, xx compute, tprint("%[compute]", debugName));
      assert(vkResult == VK_SUCCESS);
   }

   return .{ compute };
}

BindComputePipeline :: (cmd: *CommandBuffer, pipeline: ComputePipeline) {
   stage: VkShaderStageFlags = VK_SHADER_STAGE_COMPUTE_BIT;
   vkCmdBindShadersEXT(cmd.cmd, 1, *stage, *pipeline.compute);
}

DispatchCompute :: (cmd: *CommandBuffer, computeDataPointer: u64, x: u32, y: u32, z: u32) {
   // this must match ComputePipelinePushData in ApilaSpirv.
   data := u64.[
      computeDataPointer
   ];

   pushDataInfo: VkPushDataInfoEXT = .{
      sType = VK_STRUCTURE_TYPE_PUSH_DATA_INFO_EXT,
      pNext = null,
      offset = 0,
      data = .{ data.data, data.count * size_of(u64) }
   };

   vkCmdPushDataEXT(cmd.cmd, *pushDataInfo);
   vkCmdDispatch(cmd.cmd, x, y, z);
}

// argumentsPointer points to an IndirectDispatchArguments.
// the barrier between the shader that writes the arguments and this call needs VK_PIPELINE_STAGE_2_DRAW_INDIRECT_BIT in its after stage.
DispatchComputeIndirect :: (cmd: *CommandBuffer, computeDataPointer: u64, argumentsPointer: u64) {
   // this must match ComputePipelinePushData in ApilaSpirv.
   data := u64.[
      computeDataPointer
   ];

   pushDataInfo: VkPushDataInfoEXT = .{
      sType = VK_STRUCTURE_TYPE_PUSH_DATA_INFO_EXT,
      pNext = null,
      offset = 0,
      data = .{ data.data, data.count * size_of(u64) }
   };

   dispatchIndirectInfo: VkDispatchIndirect2InfoKHR = .{
      sType = VK_STRUCTURE_TYPE_DISPATCH_INDIRECT_2_INFO_KHR,
      pNext = null,
      addressRange = .{ address = argumentsPointer, size = size_of(IndirectDispatchArguments) },
      addressFlags = GPU_MALLOC_ADDRESS_FLAGS,
   };

   vkCmdPushDataEXT(cmd.cmd, *pushDataInfo);
   vkCmdDispatchIndirect2KHR(cmd.cmd, *dispatchIndirectInfo);
}

DestroyComputePipeline :: (pipeline: ComputePipeline) {
   if (pipeline.compute != null) {
      vkDestroyShaderEXT(vk.device, pipeline.compute, null);
   }
}

GetImageViewFromRenderPassAttachmentInfo :: (info: RenderPassAttachmentInfo) -> VkImageView {
   return ifx info.imageView != null then info.imageView else info.image.view;
}

Vector4ToVkClearColorValue :: (v: Vector4) -> VkClearColorValue {
   result: VkClearColorValue;
   result.float32_ = .[v.x, v.y, v.z, v.w];
   return result;
}

SetScissor :: (cmd: *CommandBuffer, x: s32, y: s32, w: u32, h: u32) {
   scissor: VkRect2D = .{ .{ x, y }, .{ w, h } };
   vkCmdSetScissorWithCountEXT(cmd.cmd, 1, *scissor);
}

SetBlendEnable :: (cmd: *CommandBuffer, enable: bool) {
   colorBlendEnables := VkBool32.[xx enable];
   vkCmdSetColorBlendEnableEXT(cmd.cmd, 0, 1, colorBlendEnables.data);
}

SetBlendMode :: (cmd: *CommandBuffer, blend: VkColorBlendEquationEXT) {
   blend_ := blend;
   vkCmdSetColorBlendEquationEXT(cmd.cmd, 0, 1, *blend_);
}

SetCullMode :: (cmd: *CommandBuffer, cullMode: VkCullModeFlags) {
   vkCmdSetCullMode(cmd.cmd, cullMode);
}

SetDepthTestEnable :: (cmd: *CommandBuffer, enable: bool) {
   vkCmdSetDepthTestEnable(cmd.cmd, xx enable);
}

SetDepthWriteEnable :: (cmd: *CommandBuffer, enable: bool) {
   vkCmdSetDepthWriteEnable(cmd.cmd, xx enable);
}

SetDepthCompareOp :: (cmd: *CommandBuffer, op: VkCompareOp) {
   vkCmdSetDepthCompareOp(cmd.cmd, op);
}

SetDepthBiasEnable :: (cmd: *CommandBuffer, enable: bool) {
   vkCmdSetDepthBiasEnable(cmd.cmd, xx enable);
}

SetDepthBias :: (cmd: *CommandBuffer, constantFactor: float32, slopeFactor: float32, clamp: float32 = 0) {
   vkCmdSetDepthBias(cmd.cmd, constantFactor, clamp, slopeFactor);
}

BeginRenderPass :: (cmd: *CommandBuffer, description: RenderPassDescription) {
   // depth only passes have no color targets
   assert(description.colorTargets.count > 0 || description.hasDepthTarget, "render pass needs at least one color target or a depth target");
   assert(!description.hasStencilTarget, "stencil not implemented");
   if (description.hasDepthTarget) {
      assert(IsDepthFormat(description.depthTarget.image.description.format), "depth target has non depth format %", description.depthTarget.image.description.format);
   }

   // the image that decides the render area and the sample count
   referenceImage := ifx description.colorTargets.count > 0 then description.colorTargets[0].image else description.depthTarget.image;

   colorAttachmentInfos := NewArray(description.colorTargets.count, VkRenderingAttachmentInfo,, temp);
   for 0..description.colorTargets.count - 1 {
      colorAttachmentInfos[it] = .{
         sType = VK_STRUCTURE_TYPE_RENDERING_ATTACHMENT_INFO,
         pNext = null,
         // clearValue = ifx description.colorTargets[it].hasClearValue then .{
         //    color = Vector4ToVkClearColorValue(description.colorTargets[it].clearValue.color),
         // } else VkClearValue.{ color = .{ float32_ = .[1, 0, 1, 1] } },
         loadOp = ifx description.colorTargets[it].hasClearValue then VK_ATTACHMENT_LOAD_OP_CLEAR else VK_ATTACHMENT_LOAD_OP_LOAD,
         storeOp = VK_ATTACHMENT_STORE_OP_STORE,
         imageLayout = VK_IMAGE_LAYOUT_GENERAL,
         imageView = GetImageViewFromRenderPassAttachmentInfo(description.colorTargets[it]),
         resolveMode = ifx description.colorTargets[it].resolveImageView != null then VK_RESOLVE_MODE_AVERAGE_BIT else VK_RESOLVE_MODE_NONE,
         resolveImageLayout = ifx description.colorTargets[it].resolveImageView != null then VK_IMAGE_LAYOUT_GENERAL else 0,
         resolveImageView = description.colorTargets[it].resolveImageView,
      };

      // untagged union update :(
      if (description.colorTargets[it].hasClearValue) {
         colorAttachmentInfos[it].clearValue.color = Vector4ToVkClearColorValue(description.colorTargets[it].clearValue.color);
      } else {
         colorAttachmentInfos[it].clearValue.color.float32_ = .[1, 0, 1, 1];
      }
   }

   depthAttachmentInfo: VkRenderingAttachmentInfo = .{
      sType = VK_STRUCTURE_TYPE_RENDERING_ATTACHMENT_INFO,
      pNext = null,
      clearValue.depthStencil = ifx description.depthTarget.hasClearValue then
                                    VkClearDepthStencilValue.{ description.depthTarget.clearValue.depth, description.depthTarget.clearValue.stencil }
                                else VkClearDepthStencilValue.{ 1, 0 },
      loadOp = ifx description.depthTarget.hasClearValue then VK_ATTACHMENT_LOAD_OP_CLEAR else VK_ATTACHMENT_LOAD_OP_LOAD,
      storeOp = VK_ATTACHMENT_STORE_OP_STORE,
      imageLayout = VK_IMAGE_LAYOUT_GENERAL,
      imageView = ifx description.hasDepthTarget then GetImageViewFromRenderPassAttachmentInfo(description.depthTarget) else null,
   };

   if (description.depthTarget.hasClearValue) {
      depthAttachmentInfo.clearValue.depthStencil = .{ description.depthTarget.clearValue.depth, description.depthTarget.clearValue.stencil };
   } else {
      depthAttachmentInfo.clearValue.depthStencil = .{ 1, 0 };
   }

   // is this is wrong? if the imageView targets a mip level then what?
   // then i think i need to use the extent of the mip level
   renderAreaWidth := referenceImage.description.size[0];
   renderAreaHeight := referenceImage.description.size[1];

   renderingInfo: VkRenderingInfo = .{
      sType = VK_STRUCTURE_TYPE_RENDERING_INFO,
      pNext = null,
      colorAttachmentCount = xx colorAttachmentInfos.count,
      pColorAttachments = colorAttachmentInfos.data,
      pDepthAttachment = *depthAttachmentInfo,
      renderArea = .{
         offset = .{ 0, 0 },
         extent = .{ renderAreaWidth, renderAreaHeight },
      },
      layerCount = 1,
      pStencilAttachment = null,
   };

   vkCmdBeginRendering(cmd.cmd, *renderingInfo);

   scissor: VkRect2D = .{ .{ 0, 0 }, .{ renderAreaWidth, renderAreaHeight } };
   vkCmdSetScissorWithCountEXT(cmd.cmd, 1, *scissor);

   viewport: VkViewport = .{ 0, xx renderAreaHeight, xx renderAreaWidth, -cast(float) renderAreaHeight, 0, 1 };
   vkCmdSetViewport(cmd.cmd, 0, 1, *viewport);
   vkCmdSetViewportWithCountEXT(cmd.cmd, 1, *viewport);

   if (description.colorTargets.count > 0) {
      colorWriteMask := NewArray(description.colorTargets.count, VkColorComponentFlags,, temp);
      for 0..colorWriteMask.count - 1 {
         colorWriteMask[it] = VK_COLOR_COMPONENT_R_BIT | VK_COLOR_COMPONENT_G_BIT | VK_COLOR_COMPONENT_B_BIT | VK_COLOR_COMPONENT_A_BIT;
      }
      vkCmdSetColorWriteMaskEXT(cmd.cmd, 0, xx colorWriteMask.count, colorWriteMask.data);
   }

   rasterizationSamples := referenceImage.description.sampleCount;
   vkCmdSetRasterizationSamplesEXT(cmd.cmd, xx rasterizationSamples);

   sampleMask := u32.[U32_MAX, U32_MAX];
   vkCmdSetSampleMaskEXT(cmd.cmd, xx rasterizationSamples, sampleMask.data);

   vkCmdSetRasterizerDiscardEnable(cmd.cmd, xx false);
   vkCmdSetFrontFace(cmd.cmd, VK_FRONT_FACE_COUNTER_CLOCKWISE);
   vkCmdSetCullMode(cmd.cmd, VK_CULL_MODE_BACK_BIT);
   vkCmdSetDepthTestEnable(cmd.cmd, xx true);
   vkCmdSetStencilTestEnable(cmd.cmd, xx false);
   vkCmdSetDepthBiasEnable(cmd.cmd, xx false);
   vkCmdSetPolygonModeEXT(cmd.cmd, VK_POLYGON_MODE_FILL);
   vkCmdSetDepthClampEnableEXT(cmd.cmd, xx false);
   vkCmdSetAlphaToCoverageEnableEXT(cmd.cmd, xx false);

   colorBlendEnables := VkBool32.[xx false];
   vkCmdSetColorBlendEnableEXT(cmd.cmd, 0, 1, colorBlendEnables.data);

   vkCmdSetDepthCompareOp(cmd.cmd, VK_COMPARE_OP_LESS);
   vkCmdSetDepthWriteEnable(cmd.cmd, xx true);
}

EndRenderPass :: (cmd: *CommandBuffer) {
   vkCmdEndRendering(cmd.cmd);
}

// index for per frame buffers.
GetFrameIndex :: (window: *Window) -> int #expand {
   return window.cpuFrameTimeline % window.swapchainImages.count;
}

// outputs to window.swapchainImageIndex
AcquireSwapchainImage :: (window: *Window) {
   window.cpuFrameTimeline += 1;

   //
   // the frameIndex calculated in Present must be the same as this one
   // meaning that window.cpuFrameTimeline must be the same across the frame
   // which means that i need to either increment window.cpuFrameTimeline at the start
   // or at the end of the frame. right now i do it at the start of the frame in this function
   //

   frameIndex := GetFrameIndex(window);
   swapchainImageIndex: u32;

   vkResult := vkWaitForFences(vk.device, 1, *window.queueSubmitFences[frameIndex], xx true, U64_MAX);
   assert(vkResult == VK_SUCCESS, "vkResult: %", vkResult);

   while (true) {
      acquireImageResult := vkAcquireNextImageKHR(
         vk.device,
         window.swapchain,
         U64_MAX,
         window.acquireImageSemaphores[frameIndex],
         null,
         *swapchainImageIndex
      );

      if (acquireImageResult == VK_ERROR_OUT_OF_DATE_KHR) {
         RecreateSwapchain(window);
         continue;
      } else if (acquireImageResult == VK_SUBOPTIMAL_KHR) {
         window.isFramebufferResized = true;
      } else {
         assert(acquireImageResult == VK_SUCCESS);
      }

      break;
   }

   vkResult = vkResetFences(vk.device, 1, *window.queueSubmitFences[frameIndex]);
   assert(vkResult == VK_SUCCESS);

   window.swapchainImageIndex = swapchainImageIndex;

   // transition layout to general
   {
      cmd := StartCommandRecording();
      defer Submit(cmd, waitSemaphores = .[.{window.acquireImageSemaphores[frameIndex], 0 /* ignored for binary semaphores */}]);

      barrier: VkImageMemoryBarrier2 = .{
         sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER_2,
         pNext = null,
         oldLayout = VK_IMAGE_LAYOUT_UNDEFINED,
         newLayout = VK_IMAGE_LAYOUT_GENERAL,
         srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
         dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
         image = window.swapchainImages[window.swapchainImageIndex].image,
         subresourceRange = .{
            aspectMask = VK_IMAGE_ASPECT_COLOR_BIT,
            baseMipLevel = 0,
            levelCount = 1,
            baseArrayLayer = 0,
            layerCount = 1
         },
         srcAccessMask = VK_ACCESS_2_NONE,
         srcStageMask = VK_PIPELINE_STAGE_2_NONE,
         dstAccessMask = VK_ACCESS_2_MEMORY_READ_BIT | VK_ACCESS_2_MEMORY_WRITE_BIT,
         dstStageMask = VK_PIPELINE_STAGE_2_COLOR_ATTACHMENT_OUTPUT_BIT | VK_PIPELINE_STAGE_2_TRANSFER_BIT,
      };

      dependencyInfo: VkDependencyInfo = .{
         sType = VK_STRUCTURE_TYPE_DEPENDENCY_INFO,
         pNext = null,
         imageMemoryBarrierCount = 1,
         pImageMemoryBarriers = *barrier
      };

      vkCmdPipelineBarrier2(cmd.cmd, *dependencyInfo);
   }
}

// generate DispatchRenderFunction overloads
#insert #run () -> string {
   builder: String_Builder;
   for 0..9 {
      print_to_builder(*builder, GenerateDispatchRenderFunction(it));
   }

   return builder_to_string(*builder);
}();

GetCommandPoolIndex :: () -> int #expand {
   commandPoolIndex: int;

   // if this is the main thread
   if (context.thread_index == 0) {
      commandPoolIndex = 0;
   } else {
      // the range is from vk.threads[0].index..vk.threads[0].index+vk.threads.count
      baseIndex := vk.threads.threads.worker_info[0].thread.index;
      commandPoolIndex = context.thread_index - baseIndex + 1; // +1 because 0 is for the main thread.
   }

   return commandPoolIndex;
}

StartCommandRecording :: () -> *CommandBuffer {
   commandPoolIndex := GetCommandPoolIndex();
   commandPool := *vk.commandPools[commandPoolIndex];

   // get an available command buffer
   gpuSemaphoreTime: u64;
   vkResult := vkGetSemaphoreCounterValue(vk.device, vk.graphicsQueueTimelineSemaphore.semaphore, *gpuSemaphoreTime);
   assert(vkResult == VK_SUCCESS);
   commandBuffer: *CommandBuffer = null;
   for cmd: commandPool.buffers {
      if (gpuSemaphoreTime >= cmd.doneTimelineValue) {
         commandBuffer = cmd;
         break;
      }
   }

   // allocate a new command buffer since all of them are busy
   if (commandBuffer == null) {
      commandBuffer = New(CommandBuffer);
      array_add(*commandPool.buffers, commandBuffer);

      allocateInfo: VkCommandBufferAllocateInfo = .{
         sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO,
         pNext = null,
         commandPool = commandPool.commandPool,
         level = VK_COMMAND_BUFFER_LEVEL_PRIMARY,
         commandBufferCount = 1,
      };

      vkResult = vkAllocateCommandBuffers(vk.device, *allocateInfo, *commandBuffer.cmd);
      assert(vkResult == VK_SUCCESS);
      VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_COMMAND_BUFFER, xx commandBuffer.cmd, tprint("vk.commandPools[%].buffers[%] command buffer", commandPoolIndex, commandPool.buffers.count - 1));
   }

   // the command buffer is done executing so its timestamp queries can be reset from the host
   if (commandBuffer.timestampDestinations.count > 0) {
      vkResetQueryPool(vk.device, commandBuffer.timestampQueryPool, 0, xx commandBuffer.timestampDestinations.count);
      commandBuffer.timestampDestinations.count = 0;
   }

   // freeing buffers in toBeFreedQueue
   {
      Thread.lock(*vk.toBeFreedQueueLock);
      defer Thread.unlock(*vk.toBeFreedQueueLock);

      while (true) {
         ok, item := Peek(*vk.toBeFreedQueue);
         if (!ok) {
            break;
         }

         if (item.timelineValue > gpuSemaphoreTime) {
            break;
         }

         ok = Dequeue(*vk.toBeFreedQueue);
         assert(ok);

         GpuFree(item.buffer);
      }
   }

   beginInfo: VkCommandBufferBeginInfo = .{
      sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO,
      pNext = null,
      flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT,
      pInheritanceInfo = null,
   };

   vkResult = vkBeginCommandBuffer(commandBuffer.cmd, *beginInfo);
   assert(vkResult == VK_SUCCESS);

   commandBuffer.doneTimelineValue = U64_MAX;

   ActivateDescriptorHeaps(commandBuffer);
   return commandBuffer;
}

// whatever AcquireSwapchainImage returned is presented
// you should call AcquireSwapchainImage then this function in order.
// you shouldnt call one of them more than once without calling the other
// there is no checks for this but it is hard to mess this up since you set up your main loop once
//
// ugly as design
// but this ugly ass design comes from the ugly ass design of vulkan swapchain and their special
// synchronization designs. so it is okay
SubmitAndPresent :: (cmd: *CommandBuffer, window: *Window) {
   frameIndex := GetFrameIndex(window);

   // transition layout to present
   {
      barrier: VkImageMemoryBarrier2 = .{
         sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER_2,
         pNext = null,
         oldLayout = VK_IMAGE_LAYOUT_GENERAL,
         newLayout = VK_IMAGE_LAYOUT_PRESENT_SRC_KHR,
         srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
         dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
         image = window.swapchainImages[window.swapchainImageIndex].image,
         subresourceRange = .{
            aspectMask = VK_IMAGE_ASPECT_COLOR_BIT,
            baseMipLevel = 0,
            levelCount = 1,
            baseArrayLayer = 0,
            layerCount = 1
         },
         srcAccessMask = VK_ACCESS_2_MEMORY_WRITE_BIT,
         srcStageMask = VK_PIPELINE_STAGE_2_COLOR_ATTACHMENT_OUTPUT_BIT | VK_PIPELINE_STAGE_2_TRANSFER_BIT,
         dstAccessMask = VK_ACCESS_2_NONE,
         dstStageMask = VK_PIPELINE_STAGE_2_NONE,
      };

      dependencyInfo: VkDependencyInfo = .{
         sType = VK_STRUCTURE_TYPE_DEPENDENCY_INFO,
         pNext = null,
         imageMemoryBarrierCount = 1,
         pImageMemoryBarriers = *barrier
      };

      vkCmdPipelineBarrier2(cmd.cmd, *dependencyInfo);
   }

   Submit(
      cmd,
      signalSemaphores = .[.{window.queueSubmitSemaphores[frameIndex], 0 /* ignored for binary semaphores */}],
      fence = window.queueSubmitFences[frameIndex]
   );

   presentInfo: VkPresentInfoKHR = .{
      sType = VK_STRUCTURE_TYPE_PRESENT_INFO_KHR,
      pNext = null,
      waitSemaphoreCount = 1,
      pWaitSemaphores = *window.queueSubmitSemaphores[frameIndex],
      swapchainCount = 1,
      pSwapchains = *window.swapchain,
      pImageIndices = *window.swapchainImageIndex,
   };

   vkQueuePresentKHRResult := vkQueuePresentKHR(vk.graphicsQueue, *presentInfo);

   if (vkQueuePresentKHRResult == VK_ERROR_OUT_OF_DATE_KHR || vkQueuePresentKHRResult == VK_SUBOPTIMAL_KHR || window.isFramebufferResized) {
      RecreateSwapchain(window);
      window.isFramebufferResized = false;
   } else {
      assert(vkQueuePresentKHRResult == VK_SUCCESS);
   }
}

// every time you submit, the timeline semaphore is incremented
// so if the counter reaches the value you submitted then it means that operations is done
// so you can know which command buffers are finished executing.
// store their signal value and if the counter exceeds that value then you are free to destroy/reset/reuse that command buffer
Submit :: (cmd: *CommandBuffer, waitSemaphores: [] Semaphore = .{}, signalSemaphores: [] Semaphore = .{}, fence: VkFence = null) {
   CopyTimestampsToDestinations(cmd);

   vkResult := vkEndCommandBuffer(cmd.cmd);
   assert(vkResult == VK_SUCCESS);

   {
      Thread.lock(*vk.graphicsQueueMutex);
      defer Thread.unlock(*vk.graphicsQueueMutex);

      vk.graphicsQueueTimelineSemaphore.value += 1;
      cmd.doneTimelineValue = vk.graphicsQueueTimelineSemaphore.value;

      commandBufferSubmitInfo: VkCommandBufferSubmitInfo = .{
         sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_SUBMIT_INFO,
         pNext = null,
         commandBuffer = cmd.cmd,
      };

      signalSemaphoreSubmitInfos := NewArray(signalSemaphores.count + 1, VkSemaphoreSubmitInfo,, temp);
      // the queue timeline semaphore is always there
      signalSemaphoreSubmitInfos[0] = .{
         sType = VK_STRUCTURE_TYPE_SEMAPHORE_SUBMIT_INFO,
         pNext = null,
         semaphore = vk.graphicsQueueTimelineSemaphore.semaphore,
         value = cmd.doneTimelineValue,
         stageMask = VK_PIPELINE_STAGE_2_ALL_COMMANDS_BIT,
      };

      for 1..signalSemaphores.count {
         signalSemaphoreSubmitInfos[it] = .{
            sType = VK_STRUCTURE_TYPE_SEMAPHORE_SUBMIT_INFO,
            pNext = null,
            semaphore = signalSemaphores[it - 1].semaphore,
            value = signalSemaphores[it - 1].value,
            stageMask = VK_PIPELINE_STAGE_2_ALL_COMMANDS_BIT,
         };
      };

      waitSemaphoreSubmitInfos := NewArray(waitSemaphores.count, VkSemaphoreSubmitInfo,, temp);
      for 0..waitSemaphoreSubmitInfos.count - 1 {
         waitSemaphoreSubmitInfos[it] = .{
            sType = VK_STRUCTURE_TYPE_SEMAPHORE_SUBMIT_INFO,
            pNext = null,
            semaphore = waitSemaphores[it].semaphore,
            value = waitSemaphores[it].value,
            stageMask = VK_PIPELINE_STAGE_2_ALL_COMMANDS_BIT,
         };
      };

      submitInfo2: VkSubmitInfo2 = .{
         sType = VK_STRUCTURE_TYPE_SUBMIT_INFO_2,
         pNext = null,
         commandBufferInfoCount = 1,
         pCommandBufferInfos = *commandBufferSubmitInfo,
         signalSemaphoreInfoCount = xx signalSemaphoreSubmitInfos.count,
         pSignalSemaphoreInfos = signalSemaphoreSubmitInfos.data,
         waitSemaphoreInfoCount = xx waitSemaphoreSubmitInfos.count,
         pWaitSemaphoreInfos = waitSemaphoreSubmitInfos.data,
      };

      vkResult = vkQueueSubmit2(vk.graphicsQueue, 1, *submitInfo2, fence);
      assert(vkResult == VK_SUCCESS);
   }

   // enquing to free the buffers in toBeFreedArray.
   // the reason i dont free them in StartCommandRecording, the way i free vk.toBeFreedQueue, is because
   // if the command buffer is never picked again or if it was a one shot command buffer it would never get freed.
   // vk.toBeFreedQueue is global and gets freed every time StartCommandRecording gets called no matter what cmd is picked.
   //       - apila, 28/11/26
   if cmd.toBeFreedArray.count > 0 {
      Thread.lock(*vk.toBeFreedQueueLock);
      defer Thread.unlock(*vk.toBeFreedQueueLock);

      for cmd.toBeFreedArray {
         Enqueue(*vk.toBeFreedQueue, .{ timelineValue = cmd.doneTimelineValue, buffer = it });
      }

      array_reset_keeping_memory(*cmd.toBeFreedArray);
   }
}

VENDOR_ID_AMD:    u32 : 0x1002;
VENDOR_ID_NVIDIA: u32 : 0x10DE;
VENDOR_ID_INTEL:  u32 : 0x8086;

GetDriverVersionString :: (driverVersion: u32, vendorId: u32) -> string {
   sb: String_Builder;

   if vendorId == {
      case VENDOR_ID_NVIDIA;
         print_to_builder(*sb, "%.%.%.%", driverVersion >> 22, (driverVersion >> 14) & 0xFF, (driverVersion >> 6) & 0xFF, driverVersion & 0x3F);
      case;
         print_to_builder(*sb, "%.%.%", driverVersion >> 22, (driverVersion >> 12) & 0x3FF, driverVersion & 0xFFF);
   }

   return builder_to_string(*sb);
}

InitializationSettings :: struct {
   desiredResourceHeapSize:   u32      = 64 * 1024; // 64 kb for no reason. i thought it was a good default Clueless
   desiredSamplerHeapSize:    u32      = 64 * 1024; // 64 kb for no reason. i thought it was a good default Clueless
   enableValidationLayers:    bool     = true;
   windowWidth:               int      = 640;
   windowHeight:              int      = 480;
   windowX:                   int      = WINDOW_POSITION_ANY; // position of the top left corner of the content area (not of the decorations) in screen coordinates. WINDOW_POSITION_ANY lets the window manager choose
   windowY:                   int      = WINDOW_POSITION_ANY;
   isWindowMaximized:         bool     = false; // windowWidth and windowHeight are still the size the window gets when it is restored
   windowTitle:               string   = "kayu";
   isWindowVisible:           bool     = true;
}

// the window manager chooses the position. windowX and windowY of InitializationSettings, parameters of CreateWindow
WINDOW_POSITION_ANY: s32 : GLFW_ANY_POSITION;   // providing the s32 type is necessary here.
                                                // it is because 0x8000_0000 is S32_MAX + 1 so cast fails without no_check. so i did it like this instead of putting no_check to the cast.
                                                //       - apila, 14/11/26

// time since initialization
GetTime :: () -> float64 {
   return glfwGetTime();
}

SetWindowShouldClose :: (window: *Window, close: bool) {
   glfwSetWindowShouldClose(window.window, xx close);
}

WindowShouldClose :: (window: *Window) -> bool {
   return xx glfwWindowShouldClose(window.window);
}

// when this function is executing no other running thread should try to create a thread because i rely on vk.threads being consecutive
//       - apila, 26/10/26
InitializeVulkanAndWindow :: (settings: InitializationSettings) -> *Window {
   #if OS == .LINUX {
      vulkan := dlopen("libvulkan.so.1", RTLD_LAZY);
      assert(vulkan != null);
      load_vulkan_loader_procedures(vulkan, dlsym);
   } else {
      #assert false;
   }

   if (settings.enableValidationLayers) {
      assert(IsValidationLayerSupported(), "enableValidationLayers is set but VK_LAYER_KHRONOS_validation is not installed");
   }

   if (glfwInit() == 0) {
      print("failed to initialize glfw\n");
      exit(69);
   }

   glfwWindowHint(GLFW_VISIBLE, xx ifx settings.isWindowVisible then GLFW_TRUE else GLFW_FALSE);
   glfwWindowHint(GLFW_CLIENT_API, GLFW_NO_API);
   // cant inline because of #c_call
   GlfwErrorCallback :: (errorCode: s32, description: *u8) #c_call {
      push_context {
         print("GLFW Error: % - %", errorCode, to_string(description));
      }
   }
   glfwSetErrorCallback(GlfwErrorCallback);
   glfwGetRequiredInstanceExtensionsCount: u32;
   requiredExtensionsByGlfw: **u8 = glfwGetRequiredInstanceExtensions(*glfwGetRequiredInstanceExtensionsCount);

   applicationInfo: VkApplicationInfo = .{
      sType = VK_STRUCTURE_TYPE_APPLICATION_INFO,
      pNext = null,
      pApplicationName = "Apila Game 10",
      applicationVersion = VK_MAKE_API_VERSION(0, 1, 0, 0),
      pEngineName = "Apila Engine 4",
      engineVersion = VK_MAKE_API_VERSION(0, 1, 0, 0),
      apiVersion = VK_MAKE_API_VERSION(0, 1, 4, 0),
   };

   instanceExtensionsToEnable := NewArray(glfwGetRequiredInstanceExtensionsCount + 1, *u8,, temp);
   instanceExtensionsToEnable[0] = to_c_string(VK_EXT_DEBUG_UTILS_EXTENSION_NAME,, temp);
   for 1..glfwGetRequiredInstanceExtensionsCount {
      instanceExtensionsToEnable[it] = requiredExtensionsByGlfw[it - 1];
   }

   validationLayers := *u8.["VK_LAYER_KHRONOS_validation\0"];
   layersToEnable: [] *u8;
   if (settings.enableValidationLayers) {
      layersToEnable = validationLayers;
   }

   instanceCreateInfo: VkInstanceCreateInfo = .{
      sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO,
      pNext = null,
      pApplicationInfo = *applicationInfo,
      enabledExtensionCount = xx instanceExtensionsToEnable.count,
      ppEnabledExtensionNames = instanceExtensionsToEnable.data,
      enabledLayerCount = xx layersToEnable.count,
      ppEnabledLayerNames = layersToEnable.data,
   };

   vkResult := vkCreateInstance(*instanceCreateInfo, null, *vk.instance);
   assert(vkResult == VK_SUCCESS);

   load_vulkan_instance_procedures(vk.instance);

   vk.physicalDevice = ChoosePhysicalDevice(vk.instance);
   physicalDeviceFeatures: VkPhysicalDeviceFeatures;

   vk.rayTracingPipelineProperties.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_RAY_TRACING_PIPELINE_PROPERTIES_KHR;
   vk.accelerationStructureProperties.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_ACCELERATION_STRUCTURE_PROPERTIES_KHR;
   vk.accelerationStructureProperties.pNext = *vk.rayTracingPipelineProperties;
   vk.descriptorHeapProperties.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_DESCRIPTOR_HEAP_PROPERTIES_EXT;
   vk.descriptorHeapProperties.pNext = *vk.accelerationStructureProperties;
   physicalDeviceProperties2: VkPhysicalDeviceProperties2 = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2,
      pNext = *vk.descriptorHeapProperties,
   };

   vkGetPhysicalDeviceProperties2(vk.physicalDevice, *physicalDeviceProperties2);
   vk.physicalDeviceProperties = physicalDeviceProperties2.properties;

   vkGetPhysicalDeviceFeatures(vk.physicalDevice, *physicalDeviceFeatures);
   print("Selected physical device: %\n", to_string(vk.physicalDeviceProperties.deviceName.data));
   print("Driver version: %\n", GetDriverVersionString(vk.physicalDeviceProperties.driverVersion, vk.physicalDeviceProperties.vendorID));
   print("API version: %\n", VkVersionToString(vk.physicalDeviceProperties.apiVersion,, temp));
   maxMsaaSamples := GetMaxSupportedMsaaSamples(vk.physicalDeviceProperties);
   vk.maxMsaaSamples = maxMsaaSamples;

   deviceExtensionProperties: [] VkExtensionProperties;
   vkResult = vkEnumerateDeviceExtensionProperties(vk.physicalDevice, "", xx *deviceExtensionProperties.count, null);
   assert(vkResult == VK_SUCCESS);

   deviceExtensionProperties.data = temporary_alloc(deviceExtensionProperties.count * size_of(VkExtensionProperties)); // cant allocate on stack. jai doesnt support it
   vkResult = vkEnumerateDeviceExtensionProperties(vk.physicalDevice, "", xx *deviceExtensionProperties.count, deviceExtensionProperties.data);
   assert(vkResult == VK_SUCCESS);

   deviceExtensionsToEnable := *u8.[
      to_c_string(VK_KHR_SWAPCHAIN_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_8BIT_STORAGE_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_PUSH_DESCRIPTOR_EXTENSION_NAME,, temp),
      to_c_string(VK_EXT_MESH_SHADER_EXTENSION_NAME,, temp),
      to_c_string(VK_EXT_EXTENDED_DYNAMIC_STATE_3_EXTENSION_NAME,, temp),
      to_c_string(VK_EXT_SHADER_OBJECT_EXTENSION_NAME,, temp),
      to_c_string(VK_EXT_DESCRIPTOR_HEAP_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_SHADER_UNTYPED_POINTERS_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_ACCELERATION_STRUCTURE_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_RAY_TRACING_PIPELINE_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_PIPELINE_LIBRARY_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_DEFERRED_HOST_OPERATIONS_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_RAY_QUERY_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_DEVICE_ADDRESS_COMMANDS_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_INTERNALLY_SYNCHRONIZED_QUEUES_EXTENSION_NAME,, temp),
      to_c_string(VK_EXT_SHADER_ATOMIC_FLOAT_EXTENSION_NAME,, temp),
      to_c_string(VK_EXT_SHADER_ATOMIC_FLOAT_2_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_SHADER_CLOCK_EXTENSION_NAME,, temp),
      to_c_string(VK_KHR_RAY_TRACING_POSITION_FETCH_EXTENSION_NAME,, temp),
      // VK_KHR_DYNAMIC_RENDERING_EXTENSION_NAME // promoted to core in 1.3
   ];

   for deviceExtensionToEnable: deviceExtensionsToEnable {
      found := false;
      for deviceExtensionProperty: deviceExtensionProperties {
         if (to_string(deviceExtensionToEnable) == to_string(deviceExtensionProperty.extensionName.data)) {
            found = true;
            break;
         }
      }

      assert(found, "Device extension % not found in the selected device %\n", to_string(deviceExtensionToEnable), to_string(vk.physicalDeviceProperties.deviceName.data));
   }

   vk.graphicsQueueFamilyIndexWithPresentSupport = U32_MAX;
   queueFamilyCount: u32 = 0;
   vkGetPhysicalDeviceQueueFamilyProperties(vk.physicalDevice, *queueFamilyCount, null);
   queueFamilyProperties: [] VkQueueFamilyProperties;
   queueFamilyProperties.count = queueFamilyCount;
   queueFamilyProperties.data = temporary_alloc(queueFamilyCount * size_of(VkQueueFamilyProperties)); // jai doesnt allow to allocate on the stack
   vkGetPhysicalDeviceQueueFamilyProperties(vk.physicalDevice, *queueFamilyCount, queueFamilyProperties.data);

   window := CreateWindowThePartBeforeDeviceCreation(settings.windowWidth, settings.windowHeight, settings.windowTitle, settings.windowX, settings.windowY, settings.isWindowMaximized);

   for 0..queueFamilyCount - 1 {
      graphicsSupport := false;
      presentSupport: VkBool32 = xx false;
      vkResult = vkGetPhysicalDeviceSurfaceSupportKHR(vk.physicalDevice, cast(u32)it, window.surface, *presentSupport);
      assert(vkResult == VK_SUCCESS);

      queueFamily: VkQueueFamilyProperties = queueFamilyProperties[it];

      if ((queueFamily.queueFlags & VK_QUEUE_GRAPHICS_BIT) != 0) {
         vk.graphicsQueueFamilyIndexWithPresentSupport = cast(u32) it;
         graphicsSupport = true;
      }

      if (graphicsSupport && presentSupport) {
         break;
      }

      if (it == queueFamilyCount - 1) {
         assert(false, "Failed to find a suitable queue family!");
      }
   }

   vk.timestampValidBits = queueFamilyProperties[vk.graphicsQueueFamilyIndexWithPresentSupport].timestampValidBits;
   assert(vk.timestampValidBits != 0, "graphics queue doesnt support timestamps");
   vk.timestampPeriod = vk.physicalDeviceProperties.limits.timestampPeriod;

   queuePriority := 1.0;
   deviceQueueCreateInfo: VkDeviceQueueCreateInfo = .{
      sType = VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO,
      pNext = null,
      queueFamilyIndex = vk.graphicsQueueFamilyIndexWithPresentSupport,
      queueCount = 1,
      pQueuePriorities = *queuePriority,
      flags = VK_DEVICE_QUEUE_CREATE_INTERNALLY_SYNCHRONIZED_BIT_KHR,
   };

   deviceFeaturesToEnable: VkPhysicalDeviceFeatures = .{
      fillModeNonSolid = xx true,
      samplerAnisotropy = xx true,
      depthClamp = xx true,
      depthBiasClamp = xx true,
      shaderInt64 = xx true,
      shaderInt16 = xx true,
   };

   rayTracingPositionFetchFeatures: VkPhysicalDeviceRayTracingPositionFetchFeaturesKHR = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_RAY_TRACING_POSITION_FETCH_FEATURES_KHR,
      pNext = null,
      rayTracingPositionFetch = xx true, // blases need VK_BUILD_ACCELERATION_STRUCTURE_ALLOW_DATA_ACCESS_BIT_KHR to fetch from
   };

   shaderClockFeatures: VkPhysicalDeviceShaderClockFeaturesKHR = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_CLOCK_FEATURES_KHR,
      pNext = *rayTracingPositionFetchFeatures,
      shaderSubgroupClock = xx true,
      shaderDeviceClock = xx true,
   };

   shaderAtomicFloat2Features: VkPhysicalDeviceShaderAtomicFloat2FeaturesEXT = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_ATOMIC_FLOAT_2_FEATURES_EXT,
      pNext = *shaderClockFeatures,
      shaderBufferFloat32AtomicMinMax = xx true,
      shaderSharedFloat32AtomicMinMax = xx true,
   };

   shaderAtomicFloatFeatures: VkPhysicalDeviceShaderAtomicFloatFeaturesEXT = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_ATOMIC_FLOAT_FEATURES_EXT,
      pNext = *shaderAtomicFloat2Features,
      shaderBufferFloat32Atomics = xx true,
      shaderBufferFloat32AtomicAdd = xx true,
      shaderSharedFloat32Atomics = xx true,
      shaderSharedFloat32AtomicAdd = xx true,
   };

   internallySynchronizedQueuesFeatures: VkPhysicalDeviceInternallySynchronizedQueuesFeaturesKHR = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_INTERNALLY_SYNCHRONIZED_QUEUES_FEATURES_KHR,
      pNext = *shaderAtomicFloatFeatures,
      internallySynchronizedQueues = xx true
   };

   deviceAddressCommandsFeatures: VkPhysicalDeviceDeviceAddressCommandsFeaturesKHR = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_DEVICE_ADDRESS_COMMANDS_FEATURES_KHR,
      pNext = *internallySynchronizedQueuesFeatures,
      deviceAddressCommands = xx true,
   };

   rayQueryFeatures: VkPhysicalDeviceRayQueryFeaturesKHR = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_RAY_QUERY_FEATURES_KHR,
      pNext = *deviceAddressCommandsFeatures,
      rayQuery = xx true,
   };

   rayTracingPipelineFeatures: VkPhysicalDeviceRayTracingPipelineFeaturesKHR = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_RAY_TRACING_PIPELINE_FEATURES_KHR,
      pNext = *rayQueryFeatures,
      rayTracingPipeline = xx true,
   };

   accelerationStructureFeatures: VkPhysicalDeviceAccelerationStructureFeaturesKHR = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_ACCELERATION_STRUCTURE_FEATURES_KHR,
      pNext = *rayTracingPipelineFeatures,
      accelerationStructure = xx true,
   };

   shaderUntypedPointersFeatures: VkPhysicalDeviceShaderUntypedPointersFeaturesKHR = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_UNTYPED_POINTERS_FEATURES_KHR,
      pNext = *accelerationStructureFeatures,
      shaderUntypedPointers = xx true,
   };

   descriptorHeapFeaturesEXT: VkPhysicalDeviceDescriptorHeapFeaturesEXT = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_DESCRIPTOR_HEAP_FEATURES_EXT,
      pNext = *shaderUntypedPointersFeatures,
      descriptorHeap = xx true,
   };

   shaderObjectFeaturesExt: VkPhysicalDeviceShaderObjectFeaturesEXT = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_OBJECT_FEATURES_EXT,
      pNext = *descriptorHeapFeaturesEXT,
      shaderObject = xx true,
   };

   extendedDynamicState3Features: VkPhysicalDeviceExtendedDynamicState3FeaturesEXT = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_EXTENDED_DYNAMIC_STATE_3_FEATURES_EXT,
      pNext = *shaderObjectFeaturesExt,
      extendedDynamicState3PolygonMode = xx true,
      extendedDynamicState3ColorBlendEnable = xx true,
      extendedDynamicState3ColorBlendEquation = xx true,
      extendedDynamicState3DepthClampEnable = xx true,
      // extendedDynamicState3RasterizationSamples = true, // bugged out
      // extendedDynamicState3SampleMask = true,           // bugged out
   };

   meshShaderFeatures: VkPhysicalDeviceMeshShaderFeaturesEXT = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_MESH_SHADER_FEATURES_EXT,
      pNext = *extendedDynamicState3Features,
      meshShader = xx true,
      taskShader = xx true,
   };

   vulkan13Features: VkPhysicalDeviceVulkan13Features = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_3_FEATURES,
      pNext = *meshShaderFeatures,
      dynamicRendering = xx true,
      synchronization2 = xx true,
      maintenance4 = xx true, // stupidass compiler optimizations
      shaderDemoteToHelperInvocation = xx true,
   };

   vulkan12Features: VkPhysicalDeviceVulkan12Features = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES,
      pNext = *vulkan13Features,
      // descriptorIndexing = true,
      storageBuffer8BitAccess = xx true,
      timelineSemaphore = xx true,
      bufferDeviceAddress = xx true,
      scalarBlockLayout = xx true,
      shaderInt8 = xx true,
      hostQueryReset = xx true,
      shaderBufferInt64Atomics = xx true,
      shaderSharedInt64Atomics = xx true,
   };

   vulkan11Features: VkPhysicalDeviceVulkan11Features = .{
      sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_FEATURES,
      pNext = *vulkan12Features,
      storageBuffer16BitAccess = xx true,
   };

   deviceCreateInfo: VkDeviceCreateInfo = .{
      sType = VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO,
      pNext = *vulkan11Features,
      pQueueCreateInfos = *deviceQueueCreateInfo,
      queueCreateInfoCount = 1,
      pEnabledFeatures = *deviceFeaturesToEnable,
      enabledLayerCount = 0,
      ppEnabledLayerNames = null,
      enabledExtensionCount = deviceExtensionsToEnable.count,
      ppEnabledExtensionNames = deviceExtensionsToEnable.data,
   };

   vkResult = vkCreateDevice(vk.physicalDevice, *deviceCreateInfo, null, *vk.device);
   assert(vkResult == VK_SUCCESS, "result: %", vkResult);
   load_vulkan_device_procedures(vk.device);
   VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_DEVICE, xx vk.device, "ApilaVkDevice");

   deviceQueueInfo: VkDeviceQueueInfo2 = .{
      sType = VK_STRUCTURE_TYPE_DEVICE_QUEUE_INFO_2,
      pNext = null,
      flags = VK_DEVICE_QUEUE_CREATE_INTERNALLY_SYNCHRONIZED_BIT_KHR,
      queueFamilyIndex = vk.graphicsQueueFamilyIndexWithPresentSupport,
      queueIndex = 0,
   };

   vkGetDeviceQueue2(vk.device, *deviceQueueInfo, *vk.graphicsQueue);
   VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_QUEUE, xx vk.graphicsQueue, "vk.graphicsQueue");
   vk.graphicsQueueTimelineSemaphore = CreateTimelineSemaphore(debugName = "vk.graphicsQueueTimelineSemaphore");
   Thread.init(*vk.graphicsQueueMutex);

   vulkanFunctions: VmaVulkanFunctions = .{
      vkGetInstanceProcAddr = vkGetInstanceProcAddr,
      vkGetDeviceProcAddr = vkGetDeviceProcAddr,
      vkGetPhysicalDeviceProperties = vkGetPhysicalDeviceProperties,
      vkGetPhysicalDeviceMemoryProperties = vkGetPhysicalDeviceMemoryProperties,
      vkAllocateMemory = vkAllocateMemory,
      vkFreeMemory = vkFreeMemory,
      vkMapMemory = vkMapMemory,
      vkUnmapMemory = vkUnmapMemory,
      vkFlushMappedMemoryRanges = vkFlushMappedMemoryRanges,
      vkInvalidateMappedMemoryRanges = vkInvalidateMappedMemoryRanges,
      vkBindBufferMemory = vkBindBufferMemory,
      vkBindImageMemory = vkBindImageMemory,
      vkGetBufferMemoryRequirements = vkGetBufferMemoryRequirements,
      vkGetImageMemoryRequirements = vkGetImageMemoryRequirements,
      vkCreateBuffer = vkCreateBuffer,
      vkDestroyBuffer = vkDestroyBuffer,
      vkCreateImage = vkCreateImage,
      vkDestroyImage = vkDestroyImage,
      vkCmdCopyBuffer = vkCmdCopyBuffer,
      vkGetBufferMemoryRequirements2KHR = vkGetBufferMemoryRequirements2KHR,
      vkGetImageMemoryRequirements2KHR = vkGetImageMemoryRequirements2KHR,
      vkBindBufferMemory2KHR = vkBindBufferMemory2KHR,
      vkBindImageMemory2KHR = vkBindImageMemory2KHR,
      vkGetPhysicalDeviceMemoryProperties2KHR = vkGetPhysicalDeviceMemoryProperties2KHR,
      vkGetDeviceBufferMemoryRequirements = vkGetDeviceBufferMemoryRequirements,
      vkGetDeviceImageMemoryRequirements = vkGetDeviceImageMemoryRequirements,
      // vkGetMemoryWin32HandleKHR = vkGetMemoryWin32HandleKHR,
   };

   vmaAllocatorCreateInfo: VmaAllocatorCreateInfo = .{
      physicalDevice = vk.physicalDevice,
      device = vk.device,
      instance = vk.instance,
      flags = xx VmaAllocatorCreateFlagBits.KHR_MAINTENANCE4_BIT | VmaAllocatorCreateFlagBits.BUFFER_DEVICE_ADDRESS_BIT,
      vulkanApiVersion = vk.physicalDeviceProperties.apiVersion,
      pVulkanFunctions = *vulkanFunctions,
   };

   vkResult = vmaCreateAllocator(*vmaAllocatorCreateInfo, *vk.vmaAllocator);
   assert(vkResult == VK_SUCCESS);

   formatCount: u32;
   vkResult = vkGetPhysicalDeviceSurfaceFormatsKHR(vk.physicalDevice, window.surface, *formatCount, null);
   assert(vkResult == VK_SUCCESS);
   surfaceFormats: [] VkSurfaceFormatKHR;
   surfaceFormats.count = formatCount;
   surfaceFormats.data = temporary_alloc(formatCount * size_of(VkSurfaceFormatKHR));

   // these are the all available formats in my machine
   // surface format: B8G8R8A8Unorm, SrgbNonLinear
   // surface format: B8G8R8A8Srgb, SrgbNonLinear
   if (formatCount != 0) {
      vkResult = vkGetPhysicalDeviceSurfaceFormatsKHR(vk.physicalDevice, window.surface, *formatCount, surfaceFormats.data);
      assert(vkResult == VK_SUCCESS);
   }

   presentModeCount: u32;
   vkResult = vkGetPhysicalDeviceSurfacePresentModesKHR(vk.physicalDevice, window.surface, *presentModeCount, null);
   assert(vkResult == VK_SUCCESS);
   vk.availablePresentModes = NewArray(presentModeCount, VkPresentModeKHR);

   if (presentModeCount != 0) {
      vkResult = vkGetPhysicalDeviceSurfacePresentModesKHR(vk.physicalDevice, window.surface, *presentModeCount, vk.availablePresentModes.data);
      assert(vkResult == VK_SUCCESS);
   }

   isSwapChainAdequate: bool = surfaceFormats.count != 0 && vk.availablePresentModes.count != 0;
   assert(isSwapChainAdequate, "Swapchain is not adequate");

   vk.surfaceFormat = ChooseSwapSurfaceFormat(surfaceFormats);
   window.presentMode = ChooseSwapPresentMode(vk.availablePresentModes);

   vk.threads = ApilaDispatch.InitializeThreads();

   // asserting that indices of vk.threads are in order
   {
      baseIndex := vk.threads.threads.worker_info[0].thread.index;
      for baseIndex..baseIndex + vk.threads.threadCount - 1 {
         it_index := it - baseIndex;
         assert(it == vk.threads.threads.worker_info[it_index].thread.index);
      }
   }

   vk.commandPools = NewArray(vk.threads.threadCount + 1, ApilaDispatch.TLSItem(CommandPool)); // not a leak. vk is a global thingy
   for 0..vk.commandPools.count - 1 {
      vk.commandPools[it].commandPool = CreateCommandPool(vk.graphicsQueueFamilyIndexWithPresentSupport);
   }

   CreateSwapchain(window);

   Thread.init(*vk.gpuPointerToAllocationInfosMutex);

   {
      vk.imageDescriptorStride = xx Align(vk.descriptorHeapProperties.imageDescriptorSize, vk.descriptorHeapProperties.imageDescriptorAlignment);
      vk.samplerDescriptorStride = xx Align(vk.descriptorHeapProperties.samplerDescriptorSize, vk.descriptorHeapProperties.samplerDescriptorAlignment);

      vk.resourceHeapSize = xx min(vk.descriptorHeapProperties.maxResourceHeapSize, settings.desiredResourceHeapSize + vk.descriptorHeapProperties.minResourceHeapReservedRange);

      // amd drivers report maxResourceHeapSize to be U32_MAX (they dont check the ram size at all).
      // so here i have to cap it. or idk maybe put an assert so that the user have to be provide a parameter to this function when calling it.
      //          - apila, 01/10/26
      assert(vk.resourceHeapSize != U32_MAX);

      vk.resourceHeapSize = Align(vk.resourceHeapSize, xx vk.descriptorHeapProperties.resourceHeapAlignment);
      vk.resourceHeap.gpu, vk.resourceHeap.cpu = GpuMalloc(vk.resourceHeapSize, xx vk.descriptorHeapProperties.resourceHeapAlignment, debugName = "image descriptor heap", IS_DESCRIPTOR_HEAP = true);

      vk.samplerHeapSize = xx min(vk.descriptorHeapProperties.maxSamplerHeapSize, settings.desiredSamplerHeapSize + vk.descriptorHeapProperties.minSamplerHeapReservedRange);
      assert(vk.samplerHeapSize != U32_MAX);

      vk.samplerHeapSize = Align(vk.samplerHeapSize, xx vk.descriptorHeapProperties.samplerHeapAlignment);
      vk.samplerHeap.gpu, vk.samplerHeap.cpu = GpuMalloc(vk.samplerHeapSize, xx vk.descriptorHeapProperties.samplerHeapAlignment, debugName = "sampler descriptor heap", IS_DESCRIPTOR_HEAP = true);

      // driver reserved ranges are at the end of the heaps, the allocators must not touch them
      InitDescriptorHeapAllocator(*vk.resourceHeapAllocator, (vk.resourceHeapSize - xx vk.descriptorHeapProperties.minResourceHeapReservedRange) / vk.imageDescriptorStride);
      InitDescriptorHeapAllocator(*vk.samplerHeapAllocator, (vk.samplerHeapSize - xx vk.descriptorHeapProperties.minSamplerHeapReservedRange) / vk.samplerDescriptorStride);
   }

   Thread.init(*vk.toBeFreedQueueLock, "toBeFreedQueueLock");

   return window;
}

CreateTimelineSemaphore :: (initialValue: u64 = 0, debugName := "") -> Semaphore {
   typeCreateInfo: VkSemaphoreTypeCreateInfo = .{
      sType = VK_STRUCTURE_TYPE_SEMAPHORE_TYPE_CREATE_INFO,
      pNext = null,
      semaphoreType = VK_SEMAPHORE_TYPE_TIMELINE,
      initialValue = initialValue,
   };

   createInfo: VkSemaphoreCreateInfo = .{
      sType = VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO,
      pNext = *typeCreateInfo,
   };

   timelineSemaphore: VkSemaphore;
   vkResult := vkCreateSemaphore(vk.device, *createInfo, null, *timelineSemaphore);
   assert(vkResult == VK_SUCCESS);
   if (debugName.count > 0) {
      VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_SEMAPHORE, xx xx timelineSemaphore, debugName);
   }

   return .{
      timelineSemaphore,
      initialValue
   };
}

CreateCommandPool :: (queueFamilyIndex: u32) -> VkCommandPool {
   assert(vk.device != null);

   poolInfo: VkCommandPoolCreateInfo = .{
      sType = VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO,
      pNext = null,
      flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT,
      queueFamilyIndex = queueFamilyIndex,
   };

   result: VkCommandPool;
   vkResult := vkCreateCommandPool(vk.device, *poolInfo, null, *result);
   assert(vkResult == VK_SUCCESS);

   return result;
}

// this is a bit high level function. this also recreates the swapchain. call this function between frames, not during you use a swapchain image.
// returning true means the present mode is the one desired, false otherwise.
//       - apila, 04/11/26
SetPresentMode :: (window: *Window, mode: VkPresentModeKHR) -> bool {
   if (window.presentMode == mode) {
      return true;
   }

   if (!array_find(vk.availablePresentModes, mode)) {
      return false;
   }

   window.presentMode = mode;
   RecreateSwapchain(window);
   return true;
}

ChooseSwapPresentMode :: (availablePresentModes: [] VkPresentModeKHR) -> VkPresentModeKHR {
   // i made this up. dont know what to pick
   presentModePreference := VkPresentModeKHR.[
      .VK_PRESENT_MODE_FIFO_KHR,
      .VK_PRESENT_MODE_FIFO_RELAXED_KHR,
      .VK_PRESENT_MODE_MAILBOX_KHR,
      .VK_PRESENT_MODE_IMMEDIATE_KHR
   ];

   for preferredMode: presentModePreference {
      if (array_find(availablePresentModes, preferredMode)) {
         return preferredMode;
      }
   }

   assert(false, "No preferred present mode found");
   return 0;
}

ChooseSwapSurfaceFormat :: (surfaceFormats: [] VkSurfaceFormatKHR) -> VkSurfaceFormatKHR {
   for availableFormat: surfaceFormats {
      if (availableFormat.format == .VK_FORMAT_B8G8R8A8_SRGB && availableFormat.colorSpace == .VK_COLOR_SPACE_SRGB_NONLINEAR_KHR) {
         return availableFormat;
      }
   }

   return surfaceFormats[0];
}

// convenient overload
VkSetDebugUtilsObjectNameExt :: (device: VkDevice, objectType: VkObjectType, handle: u64, label: string) -> VkResult {
   info: VkDebugUtilsObjectNameInfoEXT = .{
      sType = VK_STRUCTURE_TYPE_DEBUG_UTILS_OBJECT_NAME_INFO_EXT,
      pNext = null,
      objectType = objectType,
      objectHandle = handle,
      pObjectName = to_c_string(label,, temp)
   };

   return vkSetDebugUtilsObjectNameEXT(device, *info);
}

ChooseSwapExtent :: (capabilities: VkSurfaceCapabilitiesKHR, window: *GLFWwindow) -> VkExtent2D {
   if (capabilities.currentExtent.width != U32_MAX) {
      return capabilities.currentExtent;
   } else {
      result: VkExtent2D;
      width: s32;
      height: s32;
      glfwGetFramebufferSize(window, *width, *height);

      result = .{
         width = xx width,
         height = xx height
      };

      result.width = clamp(result.width, capabilities.minImageExtent.width, capabilities.maxImageExtent.width);
      result.height = clamp(result.height, capabilities.minImageExtent.height, capabilities.maxImageExtent.height);

      return result;
   }
}

GetMinImageCountToRequestInSwapchainCreation :: (surfaceCapabilities: VkSurfaceCapabilitiesKHR) -> u32 {
   minImageCount: u32 = surfaceCapabilities.minImageCount;
   maxImageCount: u32 = surfaceCapabilities.maxImageCount;

   imageCount: u32;
   imageCount = minImageCount + 1;
   if (maxImageCount > 0 && imageCount > maxImageCount) {
      imageCount = maxImageCount;
   }

   return imageCount;
}

RecreateSwapchain :: (window: *Window) {
   vkResult := vkDeviceWaitIdle(vk.device);
   assert(vkResult == VK_SUCCESS);
   DestroySwapchain(window);
   CreateSwapchain(window);
}

DestroySwapchain :: (window: *Window) {
   for 0..window.swapchainImages.count - 1 {
      vkDestroyImageView(vk.device, window.swapchainImages[it].view, null);
      vkDestroySemaphore(vk.device, window.acquireImageSemaphores[it], null);
      vkDestroySemaphore(vk.device, window.queueSubmitSemaphores[it], null);
      vkDestroyFence(vk.device, window.queueSubmitFences[it], null);
   }

   vkDestroySwapchainKHR(vk.device, window.swapchain, null);

   free(window.swapchainImages.data);
   free(window.acquireImageSemaphores.data);
   free(window.queueSubmitSemaphores.data);
   free(window.queueSubmitFences.data);
}

CreateWindow :: (width: int, height: int, title: string, x: int = WINDOW_POSITION_ANY, y: int = WINDOW_POSITION_ANY, maximized := false) -> *Window {
   window := CreateWindowThePartBeforeDeviceCreation(width, height, title, x, y, maximized);
   window.presentMode = ChooseSwapPresentMode(vk.availablePresentModes);
   CreateSwapchain(window);
   return window;
}

// outputs to window.swapchain
CreateSwapchain :: (window: *Window) {
   assert(window != null);
   assert(window.window != null);
   assert(window.surface != null);

   surfaceCapabilities: VkSurfaceCapabilitiesKHR;
   vkResult := vkGetPhysicalDeviceSurfaceCapabilitiesKHR(vk.physicalDevice, window.surface, *surfaceCapabilities);
   assert(vkResult == VK_SUCCESS);
   swapExtent: VkExtent2D = ChooseSwapExtent(surfaceCapabilities, window.window);
   minImageCountToRequestFromSwapchainCreation := GetMinImageCountToRequestInSwapchainCreation(surfaceCapabilities);

   swapchainCreateInfo: VkSwapchainCreateInfoKHR = .{
      sType = VK_STRUCTURE_TYPE_SWAPCHAIN_CREATE_INFO_KHR,
      pNext = null,
      surface = window.surface,
      minImageCount = minImageCountToRequestFromSwapchainCreation,
      imageFormat = vk.surfaceFormat.format,
      imageColorSpace = vk.surfaceFormat.colorSpace,
      imageExtent = swapExtent,
      imageArrayLayers = 1,
      imageUsage = VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_TRANSFER_DST_BIT,
      imageSharingMode = .VK_SHARING_MODE_EXCLUSIVE,
      queueFamilyIndexCount = 0,
      pQueueFamilyIndices = null,
      preTransform = surfaceCapabilities.currentTransform,
      compositeAlpha = VK_COMPOSITE_ALPHA_OPAQUE_BIT_KHR,
      presentMode = window.presentMode,
      clipped = xx true,
      oldSwapchain = null,
   };

   vkResult = vkCreateSwapchainKHR(vk.device, *swapchainCreateInfo, null, *window.swapchain);
   assert(vkResult == VK_SUCCESS);

   swapchainImageCount: u32 = 0;
   vkGetSwapchainImagesKHR(vk.device, window.swapchain, *swapchainImageCount, null);
   swapchainImages: [] VkImage;
   swapchainImages.count = swapchainImageCount;
   swapchainImages.data = temporary_alloc(swapchainImageCount * size_of(VkImage));
   vkResult = vkGetSwapchainImagesKHR(vk.device, window.swapchain, *swapchainImageCount, swapchainImages.data);
   assert(vkResult == VK_SUCCESS);

   swapchainImageViews: [] VkImageView;
   swapchainImageViews.count = swapchainImageCount;
   swapchainImageViews.data = temporary_alloc(swapchainImageCount * size_of(VkImageView));
   for 0..swapchainImageCount - 1 {
      imageViewCreateInfo: VkImageViewCreateInfo = .{
         sType = VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO,
         pNext = null,
         image = swapchainImages[it],
         viewType = VK_IMAGE_VIEW_TYPE_2D,
         format = vk.surfaceFormat.format,
         components = .{
            r = VK_COMPONENT_SWIZZLE_IDENTITY,
            g = VK_COMPONENT_SWIZZLE_IDENTITY,
            b = VK_COMPONENT_SWIZZLE_IDENTITY,
            a = VK_COMPONENT_SWIZZLE_IDENTITY,
         },
         subresourceRange = .{
            aspectMask = VK_IMAGE_ASPECT_COLOR_BIT,
            baseMipLevel = 0,
            levelCount = 1,
            baseArrayLayer = 0,
            layerCount = 1,
         },
      };

      vkResult = vkCreateImageView(vk.device, *imageViewCreateInfo, null, *swapchainImageViews[it]);
      assert(vkResult == VK_SUCCESS);
   }

   // fill in the values created by vkCreateSwapchainKHR() and vkCreateImageView()
   window.swapchainImages = NewArray(swapchainImageCount, Image);
   for 0..swapchainImageCount - 1 {
      window.swapchainImages[it].image = swapchainImages[it];
      window.swapchainImages[it].description.size = .[swapExtent.width, swapExtent.height, 1];
      window.swapchainImages[it].description.format = vk.surfaceFormat.format;
      window.swapchainImages[it].view = swapchainImageViews[it];
      window.swapchainImages[it].description.arrayLayers = 1;
      window.swapchainImages[it].description.mipLevels = 1;
      window.swapchainImages[it].description.sampleCount = 1;
      window.swapchainImages[it].description.usage = swapchainCreateInfo.imageUsage;
      window.swapchainImages[it].debugName = sprint("\"%\" swapchain image(%)", window.title, it);
      VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_IMAGE, xx window.swapchainImages[it].image, window.swapchainImages[it].debugName);
      VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_IMAGE_VIEW, xx window.swapchainImages[it].view, tprint("%[ImageView]", window.swapchainImages[it].debugName));
   }

   //
   // per frame buffers is part of swapchain becasue when you recreate the swapchain
   // you might (prolly not) get a new image count since it is the driver that decides it
   // so i have to readjust the sync objects. i can do like if size didnt change then do nothing
   // if changed then recreate but unnecessary complexity just recreate. also who the fuck resizes a window
   // when playing a game anyways
   //       - apila, 27/03/26
   //

   // per frame buffers
   window.acquireImageSemaphores = NewArray(swapchainImageCount, VkSemaphore);
   window.queueSubmitSemaphores = NewArray(swapchainImageCount, VkSemaphore);
   window.queueSubmitFences = NewArray(swapchainImageCount, VkFence);

   for 0..swapchainImageCount - 1 {
      semaphoreCreateInfo: VkSemaphoreCreateInfo = .{
         sType = VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO,
         pNext = null,
         flags = 0,
      };

      semaphore: VkSemaphore;
      vkResult := vkCreateSemaphore(vk.device, *semaphoreCreateInfo, null, *semaphore);
      assert(vkResult == VK_SUCCESS);
      VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_SEMAPHORE, xx semaphore, tprint("window.acquireImageSemaphores[%]", it));
      window.acquireImageSemaphores[it] = semaphore;

      vkResult = vkCreateSemaphore(vk.device, *semaphoreCreateInfo, null, *semaphore);
      assert(vkResult == VK_SUCCESS);
      VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_SEMAPHORE, xx semaphore, tprint("window.queueSubmitSemaphores[%]", it));
      window.queueSubmitSemaphores[it] = semaphore;

      fenceCreateInfo: VkFenceCreateInfo = .{
         sType = VK_STRUCTURE_TYPE_FENCE_CREATE_INFO,
         pNext = null,
         flags = VK_FENCE_CREATE_SIGNALED_BIT,
      };

      fence: VkFence;
      vkResult = vkCreateFence(vk.device, *fenceCreateInfo, null, *fence);
      assert(vkResult == VK_SUCCESS);
      VkSetDebugUtilsObjectNameExt(vk.device, VK_OBJECT_TYPE_FENCE, xx fence, tprint("window.queueSubmitFences[%]", it));
      window.queueSubmitFences[it] = fence;
   }
}

// creates glfw window and vulkan surface attached to it
CreateWindowThePartBeforeDeviceCreation :: (width: int, height: int, title: string, x: int = WINDOW_POSITION_ANY, y: int = WINDOW_POSITION_ANY, maximized := false) -> *Window {
   result := New(Window); // free when destroying window

   // window hints stay set for the windows created after this one, so they are set every time
   glfwWindowHint(GLFW_POSITION_X, xx x);
   glfwWindowHint(GLFW_POSITION_Y, xx y);
   glfwWindowHint(GLFW_MAXIMIZED, xx ifx maximized then GLFW_TRUE else GLFW_FALSE);

   result.window = glfwCreateWindow(xx width, xx height, to_c_string(title,, temp), null, null);

   if (result.window == null) {
      print("Failed to create GLFW window\n");
      exit(69);
   }

   result.width = width;
   result.height = height;
   result.title = title;

   if (glfwRawMouseMotionSupported() != 0) {
      glfwSetInputMode(result.window, GLFW_RAW_MOUSE_MOTION, 1);
   }

   WindowSizeCallback: GLFWwindowsizefun : (glfwWindow: *GLFWwindow, width: s32, height: s32) #c_call {
      push_context {
         found, window := table_find(*glfwWindowToWindow, glfwWindow);
         assert(found);
         window.width = width;
         window.height = height;
      }
   };
   glfwSetWindowSizeCallback(result.window, WindowSizeCallback);

   KeyCallback: GLFWkeyfun : (glfwWindow: *GLFWwindow, key: s32, scancode: s32, action: s32, mods: s32) #c_call {
      // if (action == GLFW_PRESS) {
      //    result.input.keyboard.keys[(int)key] = true;
      // } else if (action == GLFW_RELEASE) {
      //    result.input.keyboard.keys[(int)key] = false;
      // }

      // when i press
      // - volume up
      // - volume down
      // - next track
      // - previous track
      // - play/stop
      // i get GLFW_KEY_UNKNOWN which is -1 and it crashes.
      // this didnt use to happen but now happens idk why.
      //    - apila, 22/11/25
      if (key == GLFW_KEY_UNKNOWN) {
         return;
      }

      push_context {
         found, window := table_find(*glfwWindowToWindow, glfwWindow);
         assert(found);

         polledEvent: PolledEvent;
         polledEvent.type = .Key;
         polledEvent.key = .{
            action = action,
            key = key
         };

         Enqueue(*window.input.polledEventsQueue, polledEvent);
      }
   };
   glfwSetKeyCallback(result.window, KeyCallback);

   CharCallback: GLFWcharfun : (glfwWindow: *GLFWwindow, c: u32) #c_call {
      push_context {
         found, window := table_find(*glfwWindowToWindow, glfwWindow);
         assert(found);

         polledEvent: PolledEvent;
         polledEvent.type = .Character;
         polledEvent.character = c;

         Enqueue(*window.input.polledEventsQueue, polledEvent);
      }
   };
   glfwSetCharCallback(result.window, CharCallback);

   MouseButtonCallback: GLFWmousebuttonfun : (glfwWindow: *GLFWwindow, button: s32, action: s32, mods: s32) #c_call {
      // if (action == GLFW_PRESS) {
      //    result.input.mouse.buttons[(int)button] = true;
      // } else if (action == GLFW_RELEASE) {
      //    result.input.mouse.buttons[(int)button] = false;
      // }

      push_context {
         found, window := table_find(*glfwWindowToWindow, glfwWindow);
         assert(found);

         polledEvent: PolledEvent;
         polledEvent.type = .MouseButton;
         polledEvent.mouseButton = .{
            action = action,
            button = button
         };

         Enqueue(*window.input.polledEventsQueue, polledEvent);
      }
   };
   glfwSetMouseButtonCallback(result.window, MouseButtonCallback);

   CursorPosCallback: GLFWcursorposfun : (glfwWindow: *GLFWwindow, xpos: float64, ypos: float64) #c_call {
      // result.input.mouse.position = new Vector2((float)xpos, result.size.y - (float)ypos);

      push_context {
         found, window := table_find(*glfwWindowToWindow, glfwWindow);
         assert(found);

         polledEvent: PolledEvent;
         polledEvent.type = .CursorPosition;
         polledEvent.cursorPosition = .{ xx xpos, xx (window.height - ypos) };

         Enqueue(*window.input.polledEventsQueue, polledEvent);
      }
   };
   glfwSetCursorPosCallback(result.window, CursorPosCallback);

   ScrollCallback: GLFWscrollfun : (glfwWindow: *GLFWwindow, xoffset: float64, yoffset: float64) #c_call {
      // result.input.mouse.wheel = (float)yoffset;

      push_context {
         found, window := table_find(*glfwWindowToWindow, glfwWindow);
         assert(found);

         polledEvent: PolledEvent;
         polledEvent.type = .Scroll;
         polledEvent.scroll = .{
            yOffset = xx yoffset,
            xOffset = xx xoffset
         };

         Enqueue(*window.input.polledEventsQueue, polledEvent);
      }
   };
   glfwSetScrollCallback(result.window, ScrollCallback);

   FramebufferSizeCallback: GLFWframebuffersizefun : (glfwWindow: *GLFWwindow, width: s32, height: s32) #c_call {
      push_context {
         found, window := table_find(*glfwWindowToWindow, glfwWindow);
         assert(found);

         window.isFramebufferResized = true;
      }
   };
   glfwSetFramebufferSizeCallback(result.window, FramebufferSizeCallback);

   WindowFocusCallback: GLFWwindowfocusfun : (glfwWindow: *GLFWwindow, focused: s32) -> void #c_call {
      push_context {
         found, window := table_find(*glfwWindowToWindow, glfwWindow);
         assert(found);

         window.isFocused = xx focused;
      }
   };
   glfwSetWindowFocusCallback(result.window, WindowFocusCallback);

   result.isFocused = xx glfwGetWindowAttrib(result.window, GLFW_FOCUSED);

   vkResult := glfwCreateWindowSurface(vk.instance, result.window, null, *result.surface);
   assert(vkResult == VK_SUCCESS);

   table_add(*glfwWindowToWindow, result.window, result);
   return result;
}

// must be called only once per frame per window
UpdateInput :: (window: *Window) {
   window.input.mouse.positionLastFrame = window.input.mouse.position;
   window.input.mouse.wheel = 0;
   window.input.mouse.horizontalWheel = 0;
   Clear(*window.input.polledEventsQueue);
   memset(*window.input.keyboard.pressedKeys, 0, window.input.keyboard.pressedKeys.count * size_of(type_of(window.input.keyboard.pressedKeys[0])));
   memset(*window.input.keyboard.releasedKeys, 0, window.input.keyboard.releasedKeys.count * size_of(type_of(window.input.keyboard.releasedKeys[0])));
   memset(*window.input.mouse.buttonsPressed, 0, window.input.mouse.buttonsPressed.count * size_of(type_of(window.input.mouse.buttonsPressed[0])));
   memset(*window.input.mouse.buttonsReleased, 0, window.input.mouse.buttonsReleased.count * size_of(type_of(window.input.mouse.buttonsReleased[0])));

   glfwPollEvents();

   for polledEvent: window.input.polledEventsQueue {
      if #complete polledEvent.type == {
         case .Key; {
            if (polledEvent.key.action == GLFW_PRESS) {
               window.input.keyboard.pressedKeys[polledEvent.key.key] += 1;
               window.input.keyboard.keysDown[polledEvent.key.key] = true;
            } else if (polledEvent.key.action == GLFW_RELEASE) {
               window.input.keyboard.releasedKeys[polledEvent.key.key] += 1;
               window.input.keyboard.keysDown[polledEvent.key.key] = false;
            }
         }

         case .MouseButton; {
            if (polledEvent.mouseButton.action == GLFW_PRESS) {
               window.input.mouse.buttonsPressed[polledEvent.mouseButton.button] += 1;
               window.input.mouse.buttonsDown[polledEvent.mouseButton.button] = true;
            } else if (polledEvent.mouseButton.action == GLFW_RELEASE) {
               window.input.mouse.buttonsReleased[polledEvent.mouseButton.button] += 1;
               window.input.mouse.buttonsDown[polledEvent.mouseButton.button] = false;
            }
         }

         case .CursorPosition; {
            window.input.mouse.position = polledEvent.cursorPosition;
         }

         case .Scroll; {
            window.input.mouse.wheel += polledEvent.scroll.yOffset;
            window.input.mouse.horizontalWheel += polledEvent.scroll.xOffset;
         }

         case .Character; {
            // characters are read by iterating over the polledEventsQueue directly. why? because you want this data for text inputs
            // and the order matters, so you can iterate over the queue and then correctly update the text. char callback doesnt report backspaces or enter keys.
            // if you happen to type multiple characters and enter at the same time, it is unclear when the enter was pressed. but if you iterate over polledEventsQueue,
            // you know the order.
            //       - apila, 15/11/26
         }

         case .None; assert(false, "polled event type was none.");
         case; assert(false, "switch case should be exhaustive. polledEvent.type: %", polledEvent.type);
      }
   }
}

// position of the top left corner of the content area (not of the decorations) in screen coordinates.
GetWindowPosition :: (window: *Window) -> Int2 {
   x, y: s32;
   glfwGetWindowPos(window.window, *x, *y);
   return .{x, y};
}

SetWindowPosition :: (window: *Window, x: int, y: int) {
   glfwSetWindowPos(window.window, xx x, xx y);
}

IsWindowMaximized :: (window: *Window) -> bool {
   return glfwGetWindowAttrib(window.window, GLFW_MAXIMIZED) != 0;
}

IsWindowMinimized :: (window: *Window) -> bool {
   return glfwGetWindowAttrib(window.window, GLFW_ICONIFIED) != 0;
}

IsWindowFocused :: (window: *Window) -> bool {
   return window.isFocused;
}

MaximizeWindow :: (window: *Window) {
   glfwMaximizeWindow(window.window);
}

RestoreWindow :: (window: *Window) {
   glfwRestoreWindow(window.window);
}

SetClipboardText :: (text: string) {
   cString := to_c_string(text);
   defer free(cString); // glfw immeadiately consumes the string.
   glfwSetClipboardString(null, cString);
}

GetClipboardText :: () -> string {
   cString := glfwGetClipboardString(null);
   return to_string(cString);
}

GetInputEvents :: (window: *Window) -> *Queue(PolledEvent) {
   return *window.input.polledEventsQueue;
}

IsKeyDown :: (window: *Window, key: KeyboardKey) -> bool {
   return window.input.keyboard.keysDown[key];
}

IsKeyPressed :: (window: *Window, key: KeyboardKey) -> bool {
   return window.input.keyboard.pressedKeys[key] > 0;
}

IsKeyReleased :: (window: *Window, key: KeyboardKey) -> bool {
   return window.input.keyboard.releasedKeys[key] > 0;
}

IsMouseButtonDown :: (window: *Window, button: MouseButton) -> bool {
   return window.input.mouse.buttonsDown[button];
}

IsMouseButtonPressed :: (window: *Window, button: MouseButton) -> bool {
   return window.input.mouse.buttonsPressed[button] > 0;
}

IsMouseButtonReleased :: (window: *Window, button: MouseButton) -> bool {
   return window.input.mouse.buttonsReleased[button] > 0;
}

GetMousePosition :: (window: *Window) -> Vector2 {
   return window.input.mouse.position;
}

GetMouseDelta :: (window: *Window) -> Vector2 {
   return window.input.mouse.position - window.input.mouse.positionLastFrame;
}

GetMouseWheel :: (window: *Window) -> float {
   return window.input.mouse.wheel;
}

ChoosePhysicalDevice :: (instance: VkInstance) -> VkPhysicalDevice {
   assert(instance != null);

   deviceCount: u32 = 0;
   result := vkEnumeratePhysicalDevices(instance, *deviceCount, null);
   assert(result == VK_SUCCESS);
   assert(deviceCount != 0, "Failed to find GPUs with Vulkan support!");

   // physicalDevices: [deviceCount] VkPhysicalDevice; // cant allocate stuff on the stack. wtf jai? no alloca support as of yet. 17/03/26
   physicalDevices: [] VkPhysicalDevice;
   physicalDevices.data = temporary_alloc(deviceCount * size_of(VkPhysicalDevice));
   physicalDevices.count = deviceCount;
   vkEnumeratePhysicalDevices(instance, *deviceCount, physicalDevices.data);

   meshShaderSupportedGpus := FilterGpusThatSupportMeshShaders(physicalDevices);
   if (meshShaderSupportedGpus.count == 0) {
      print("No GPU with mesh shader support found! Found devices:\n");
      for physicalDevices {
         properties: VkPhysicalDeviceProperties;
         vkGetPhysicalDeviceProperties(it, *properties);
         print("\t%\n", to_string(properties.deviceName.data));
      }

      assert(false);
   }

   discreteGpu, ok := GetFirstDiscreteGpu(meshShaderSupportedGpus);

   if (ok) {
      return discreteGpu;
   } else {
      return meshShaderSupportedGpus[0];
   }
}

FilterGpusThatSupportMeshShaders :: (gpus: [] VkPhysicalDevice) -> [] VkPhysicalDevice {
   filteredGpus: [..] VkPhysicalDevice;
   filteredGpus.allocator = temp;

   for gpus {
      meshShaderFeatures: VkPhysicalDeviceMeshShaderFeaturesEXT = .{
         sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_MESH_SHADER_FEATURES_EXT,
         pNext = null,
      };

      features2: VkPhysicalDeviceFeatures2 = .{
         sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2,
         pNext = *meshShaderFeatures,
      };

      vkGetPhysicalDeviceFeatures2(it, *features2);

      if (meshShaderFeatures.meshShader && meshShaderFeatures.taskShader) {
         array_add(*filteredGpus, it);
      }
   }

   return filteredGpus;
}

GetFirstDiscreteGpu :: (gpus: [] VkPhysicalDevice) -> VkPhysicalDevice, bool {
   for gpus {
      properties: VkPhysicalDeviceProperties;
      vkGetPhysicalDeviceProperties(it, *properties);

      if (properties.deviceType == VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU) {
         return it, true;
      }
   }

   return xx void, false;
}

VkVersionToString :: (version: u32) -> string {
   return sprint("%.%.%.%", VK_API_VERSION_VARIANT(version), VK_API_VERSION_MAJOR(version), VK_API_VERSION_MINOR(version), VK_API_VERSION_PATCH(version));
}

GetMaxSupportedMsaaSamples :: (physicalDeviceProperties: VkPhysicalDeviceProperties) -> VkSampleCountFlags {
   counts: VkSampleCountFlags = physicalDeviceProperties.limits.framebufferColorSampleCounts & physicalDeviceProperties.limits.framebufferDepthSampleCounts;

   if ((counts & VK_SAMPLE_COUNT_64_BIT) != 0) {
      return VK_SAMPLE_COUNT_64_BIT;
   } else if ((counts & VK_SAMPLE_COUNT_32_BIT) != 0) {
      return VK_SAMPLE_COUNT_32_BIT;
   } else if ((counts & VK_SAMPLE_COUNT_16_BIT) != 0) {
      return VK_SAMPLE_COUNT_16_BIT;
   } else if ((counts & VK_SAMPLE_COUNT_8_BIT) != 0) {
      return VK_SAMPLE_COUNT_8_BIT;
   } else if ((counts & VK_SAMPLE_COUNT_4_BIT) != 0) {
      return VK_SAMPLE_COUNT_4_BIT;
   } else if ((counts & VK_SAMPLE_COUNT_2_BIT) != 0) {
      return VK_SAMPLE_COUNT_2_BIT;
   }

   return VK_SAMPLE_COUNT_1_BIT;
}

IsValidationLayerSupported :: () -> bool {
   layerCount: u32;
   vkEnumerateInstanceLayerProperties(*layerCount, null);

   availableLayers := NewArray(layerCount, VkLayerProperties,, temp);
   vkEnumerateInstanceLayerProperties(*layerCount, availableLayers.data);

   for layerProperties: availableLayers {
      if ("VK_LAYER_KHRONOS_validation" == to_string(layerProperties.layerName)) {
         return true;
      }
   }

   return false;
}

#scope_file
WriteSamplerDescriptors :: (startIndex: int, descriptors: [] SamplerInfo) {
   samplerCreateInfos := NewArray(descriptors.count, VkSamplerCreateInfo,, temp);
   hostAddressRanges := NewArray(descriptors.count, VkHostAddressRangeEXT,, temp);

   for descriptors {
      samplerCreateInfos[it_index] = .{
         sType = VK_STRUCTURE_TYPE_SAMPLER_CREATE_INFO,
         pNext = null,
         flags = 0,
         magFilter = it.magFilter,
         minFilter = it.minFilter,
         mipmapMode = it.mipmapMode,
         addressModeU = it.addressModeU,
         addressModeV = it.addressModeV,
         addressModeW = it.addressModeW,
         mipLodBias = 0,
         anisotropyEnable = xx it.anisotropyEnable,
         maxAnisotropy = min(it.maxAnisotropy, vk.physicalDeviceProperties.limits.maxSamplerAnisotropy),
         compareEnable = xx it.compareEnable,
         compareOp = it.compareOp,
         minLod = 0,
         maxLod = VK_LOD_CLAMP_NONE, // goes as far as your mipLevels goes
         borderColor = it.borderColor,
         unnormalizedCoordinates = xx false,
      };

      index := startIndex + it_index;
      hostAddressRanges[it_index] = .{
         address = vk.samplerHeap.cpu.(*u8) + (index * vk.samplerDescriptorStride),
         size = vk.descriptorHeapProperties.samplerDescriptorSize,
      };
   }

   vkResult := vkWriteSamplerDescriptorsEXT(vk.device, xx samplerCreateInfos.count, samplerCreateInfos.data, hostAddressRanges.data);
   assert(vkResult == VK_SUCCESS);
}

// this has the same problem. stencils cant be written if the format is depth+stencil. read the comment above CopyImageToBuffer.
//       - apila, 01/11/26
WriteImageDescriptors :: (startIndex: int, descriptors: [] Image, type: ImageDescriptorType) {
   resourceDescriptorInfos := NewArray(descriptors.count, VkResourceDescriptorInfoEXT,, temp);
   hostAddressRanges := NewArray(descriptors.count, VkHostAddressRangeEXT,, temp);
   imageViewCreateInfos := NewArray(descriptors.count, VkImageViewCreateInfo,, temp);
   imageDescriptorInfos := NewArray(descriptors.count, VkImageDescriptorInfoEXT,, temp);

   for descriptors {
      imageViewCreateInfos[it_index] = .{
         sType = VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO,
         pNext = null,
         flags = 0,
         image = it.image,
         viewType = VK_IMAGE_VIEW_TYPE_2D,
         format = it.description.format,
         components = .{
            r = VK_COMPONENT_SWIZZLE_IDENTITY,
            g = VK_COMPONENT_SWIZZLE_IDENTITY,
            b = VK_COMPONENT_SWIZZLE_IDENTITY,
            a = VK_COMPONENT_SWIZZLE_IDENTITY,
         },
         subresourceRange = .{
            aspectMask = FormatSingleAspect(it.description.format),
            baseMipLevel = 0,
            levelCount = it.description.mipLevels,
            baseArrayLayer = 0,
            layerCount = 1,
         },
      };

      imageDescriptorInfos[it_index] = .{
         sType = VK_STRUCTURE_TYPE_IMAGE_DESCRIPTOR_INFO_EXT,
         pNext = null,
         pView = *imageViewCreateInfos[it_index],
         layout = VK_IMAGE_LAYOUT_GENERAL,
      };

      resourceDescriptorInfos[it_index] = .{
         sType = VK_STRUCTURE_TYPE_RESOURCE_DESCRIPTOR_INFO_EXT,
         pNext = null,
         type = xx type,
         data.pImage = *imageDescriptorInfos[it_index],
      };

      index := startIndex + it_index;
      hostAddressRanges[it_index] = .{
         address = vk.resourceHeap.cpu.(*u8) + (index * vk.imageDescriptorStride),
         size = vk.descriptorHeapProperties.imageDescriptorSize,
      };
   }

   vkResult := vkWriteResourceDescriptorsEXT(vk.device, xx resourceDescriptorInfos.count, resourceDescriptorInfos.data, hostAddressRanges.data);
   assert(vkResult == VK_SUCCESS);
}

// free list allocator for the descriptor heaps. works with slot indices and doesnt know anything about bytes.
// every heap has only one descriptor type so every slot has the same size and there is no alignment to deal with.
// still keeps ranges of free slots (rather than single slots) because the descriptors of one write must be contiguous.
DescriptorHeapAllocator :: struct {
   Block :: struct {
      index:   int;
      count:   int;
   }

   freeBlocks:    [..] Block;       // sorted by index. adjacent blocks are always merged so no two blocks touch each other
   allocations:   Table(int, int);  // index -> count. so the user only needs to give back the index to free
   mutex:         Thread.Mutex;
}

InitDescriptorHeapAllocator :: (allocator: *DescriptorHeapAllocator, slotCount: int) {
   Thread.init(*allocator.mutex);
   array_add(*allocator.freeBlocks, .{ index = 0, count = slotCount });
}

// first fit
DescriptorHeapAlloc :: (allocator: *DescriptorHeapAllocator, count: int) -> index: int {
   assert(count > 0, "cant write 0 descriptors");

   Thread.lock(*allocator.mutex);
   defer Thread.unlock(*allocator.mutex);

   for * block, blockIndex: allocator.freeBlocks {
      if block.count < count continue;

      index := block.index;
      if block.count == count {
         array_ordered_remove_by_index(*allocator.freeBlocks, blockIndex);
      } else {
         block.index += count;
         block.count -= count;
      }

      table_add(*allocator.allocations, index, count);
      return index;
   }

   assert(false, "descriptor heap is full (requested % descriptors). increase the desired heap size in InitializationSettings", count);
   return -1;
}

DescriptorHeapFree :: (allocator: *DescriptorHeapAllocator, index: int) {
   Thread.lock(*allocator.mutex);
   defer Thread.unlock(*allocator.mutex);

   found, count := table_remove(*allocator.allocations, index);
   assert(found, "no descriptors at index %. double erase or invalid index", index);

   end := index + count;
   blocks := *allocator.freeBlocks;

   // where the freed range would be inserted to keep the list sorted (index of the first block after the freed range).
   // can be blocks.count if the freed range is after every free block. the previous block (if exists) is always at insertIndex - 1
   insertIndex := 0;
   while insertIndex < blocks.count && blocks.data[insertIndex].index < index  insertIndex += 1;

   mergePrev := insertIndex > 0 && blocks.data[insertIndex - 1].index + blocks.data[insertIndex - 1].count == index;
   mergeNext := insertIndex < blocks.count && blocks.data[insertIndex].index == end;

   if mergePrev && mergeNext {
      blocks.data[insertIndex - 1].count += count + blocks.data[insertIndex].count;
      array_ordered_remove_by_index(blocks, insertIndex);
   } else if mergePrev {
      blocks.data[insertIndex - 1].count += count;
   } else if mergeNext {
      blocks.data[insertIndex].index = index;
      blocks.data[insertIndex].count += count;
   } else {
      array_insert_at(blocks, .{ index = index, count = count }, insertIndex);
   }
}

GenerateDispatchRenderFunction :: (parameterCount: int) -> string {
   b: String_Builder;

   print_to_builder(*b, "DispatchRenderFunction :: (function: #type (");

   if (parameterCount > 0) {
      for 0..parameterCount - 2 {
         print_to_builder(*b, "_: $T%, ", it);
      }
      print_to_builder(*b, "_: $T%", parameterCount - 1);
   }

   print_to_builder(*b, ") -> ()");

   for 0..parameterCount - 1 {
      print_to_builder(*b, ", p%1: T%1", it);
   }

   print_to_builder(*b, ") {\n");

   print_to_builder(*b, "   ApilaDispatch.DispatchFunction(vk.threads, function");

   for 0..parameterCount - 1 {
      print_to_builder(*b, ", p%", it);
   }
   print_to_builder(*b, ");\n");

   print_to_builder(*b, "}\n");

   return builder_to_string(*b);
}

#scope_module

// if you dont call this you cant access to the descriptor heaps in the shaders.
// i dont do this automatically in StartCommandRecording because the command buffer may not use the descriptor heaps at all and this is often the case.
// idk how much of an api overhead it is to call this function. considering the convinience we get from this being automatically called in the StartCommandRecording,
// it might worth the performance penalty of calling this for every command buffer ever recorded. idk tho and didnt create a benchmark so im gonna keep this design for now
//    - apila, 29/03/26
//
// i tested it today and to my surpise it was even just a little faster to enable this at every command buffer recorded (amd radv, maybe nvidia different idk). i mean idk, it is probably a noise.
// this function now automatically called.
//    - apila, 07/11/26
ActivateDescriptorHeaps :: (cmd: *CommandBuffer) {
   resourceHeapBindInfo: VkBindHeapInfoEXT = .{
      sType = VK_STRUCTURE_TYPE_BIND_HEAP_INFO_EXT,
      pNext = null,
      heapRange = .{
         address = vk.resourceHeap.gpu,
         size = xx vk.resourceHeapSize,
      },
      reservedRangeOffset = xx vk.resourceHeapSize - vk.descriptorHeapProperties.minResourceHeapReservedRange,
      reservedRangeSize = vk.descriptorHeapProperties.minResourceHeapReservedRange,
   };

   vkCmdBindResourceHeapEXT(cmd.cmd, *resourceHeapBindInfo);

   samplerHeapBindInfo: VkBindHeapInfoEXT = .{
      sType = VK_STRUCTURE_TYPE_BIND_HEAP_INFO_EXT,
      heapRange = .{
         address = vk.samplerHeap.gpu,
         size = xx vk.samplerHeapSize,
      },
      reservedRangeOffset = xx vk.samplerHeapSize - vk.descriptorHeapProperties.minSamplerHeapReservedRange,
      reservedRangeSize = vk.descriptorHeapProperties.minSamplerHeapReservedRange,
   };

   vkCmdBindSamplerHeapEXT(cmd.cmd, *samplerHeapBindInfo);
}
