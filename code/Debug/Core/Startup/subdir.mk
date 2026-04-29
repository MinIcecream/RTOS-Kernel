################################################################################
# Automatically-generated file. Do not edit!
# Toolchain: GNU Tools for STM32 (13.3.rel1)
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
S_SRCS += \
../Core/Startup/pendsv_handler.s \
../Core/Startup/startup_stm32f401retx.s \
../Core/Startup/svc_handler.s 

OBJS += \
./Core/Startup/pendsv_handler.o \
./Core/Startup/startup_stm32f401retx.o \
./Core/Startup/svc_handler.o 

S_DEPS += \
./Core/Startup/pendsv_handler.d \
./Core/Startup/startup_stm32f401retx.d \
./Core/Startup/svc_handler.d 


# Each subdirectory must supply rules for building sources it contributes
Core/Startup/%.o: ../Core/Startup/%.s Core/Startup/subdir.mk
	arm-none-eabi-gcc -mcpu=cortex-m4 -g3 -DDEBUG -c -x assembler-with-cpp -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" --specs=nano.specs -mfpu=fpv4-sp-d16 -mfloat-abi=hard -mthumb -o "$@" "$<"

clean: clean-Core-2f-Startup

clean-Core-2f-Startup:
	-$(RM) ./Core/Startup/pendsv_handler.d ./Core/Startup/pendsv_handler.o ./Core/Startup/startup_stm32f401retx.d ./Core/Startup/startup_stm32f401retx.o ./Core/Startup/svc_handler.d ./Core/Startup/svc_handler.o

.PHONY: clean-Core-2f-Startup

