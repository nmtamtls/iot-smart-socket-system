// #include <stdio.h>
// #include <string.h>
// #include <math.h>

// #include "freertos/FreeRTOS.h"
// #include "freertos/task.h"
// #include "freertos/event_groups.h"

// #include "esp_wifi.h"
// #include "esp_event.h"
// #include "esp_log.h"
// #include "nvs_flash.h"

// #include "mqtt_client.h"
// #include "driver/gpio.h"
// #include "cJSON.h"

// #include "esp_adc/adc_oneshot.h"
// #include "esp_adc/adc_cali.h"
// #include "esp_adc/adc_cali_scheme.h"

// /* =====================================================
//  * CẤU HÌNH HỆ THỐNG
//  * ===================================================== */
// #define TAG "SMART_SWITCH"

// // WiFi & MQTT
// #define ESP_WIFI_SSID      "Exit"
// #define ESP_WIFI_PASS      "TAk0_NaMe_Ex1T"
// #define ESP_MQTT_BROKER    "mqtt://192.168.0.199:1883"
// #define MQTT_TOPIC_SUB     "home/relay"
// #define MQTT_TOPIC_PUB     "home/relay/status"

// // Hardware Pinout
// #define RELAY_GPIO         GPIO_NUM_8
// #define RELAY_ON_LEVEL     1
// #define RELAY_OFF_LEVEL    0

// // Cấu hình Sensor ACS712
// #define ADC_UNIT           ADC_UNIT_1
// #define ADC_CHANNEL        ADC_CHANNEL_3
// #define ADC_ATTEN          ADC_ATTEN_DB_12
// #define ACS_SENSITIVITY    185.0f      // 185mV/A cho module 5A
// #define NOISE_THRESHOLD    0.08f       
// #define MAINS_VOLTAGE      220.0f
// #define POWER_FACTOR       0.65f

// // THÔNG TIN QR CỐ ĐỊNH ĐỂ XÁC THỰC
// #define EXPECTED_DEVICE_ID "ESP32_01"
// #define EXPECTED_SECRET    "MINH_TAM_HUU_PHAT"

// /* =====================================================
//  * BIẾN TOÀN CỤC
//  * ===================================================== */
// static EventGroupHandle_t wifi_event_group;
// #define WIFI_CONNECTED_BIT BIT0

// static bool relay_on = false;
// static esp_mqtt_client_handle_t global_client = NULL;
// static adc_oneshot_unit_handle_t adc_handle;
// static adc_cali_handle_t adc_cali;
// static bool adc_calibrated = false;

// /* =====================================================
//  * XỬ LÝ WIFI
//  * ===================================================== */
// static void wifi_event_handler(void *arg, esp_event_base_t event_base, int32_t event_id, void *event_data) {
//     if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_START) esp_wifi_connect();
//     else if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_DISCONNECTED) esp_wifi_connect();
//     else if (event_base == IP_EVENT && event_id == IP_EVENT_STA_GOT_IP) xEventGroupSetBits(wifi_event_group, WIFI_CONNECTED_BIT);
// }

// static void wifi_init(void) {
//     wifi_event_group = xEventGroupCreate();
//     esp_netif_init();
//     esp_event_loop_create_default();
//     esp_netif_create_default_wifi_sta();
//     wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
//     esp_wifi_init(&cfg);
//     esp_event_handler_register(WIFI_EVENT, ESP_EVENT_ANY_ID, &wifi_event_handler, NULL);
//     esp_event_handler_register(IP_EVENT, IP_EVENT_STA_GOT_IP, &wifi_event_handler, NULL);
//     wifi_config_t wifi_config = { .sta = { .ssid = ESP_WIFI_SSID, .password = ESP_WIFI_PASS } };
//     esp_wifi_set_mode(WIFI_MODE_STA);
//     esp_wifi_set_config(WIFI_IF_STA, &wifi_config);
//     esp_wifi_start();
//     xEventGroupWaitBits(wifi_event_group, WIFI_CONNECTED_BIT, false, true, portMAX_DELAY);
//     ESP_LOGI(TAG, "WiFi Connected.");
// }

// /* =====================================================
//  * XỬ LÝ MQTT & XÁC THỰC QR JSON
//  * ===================================================== */
// static void mqtt_event_handler(void *arg, esp_event_base_t base, int32_t event_id, void *event_data) {
//     esp_mqtt_event_handle_t event = event_data;
//     if (event_id == MQTT_EVENT_CONNECTED) {
//         esp_mqtt_client_subscribe(event->client, MQTT_TOPIC_SUB, 1);
//     } 
//     else if (event_id == MQTT_EVENT_DATA) {
//         bool qr_error = false;
//         char *error_detail = "None";
//         bool is_qr_msg = false;

//         // 1. Lệnh điều khiển trực tiếp (0 hoặc 1)
//         if (event->data_len == 1 && strncmp(event->data, "1", 1) == 0) {
//             gpio_set_level(RELAY_GPIO, RELAY_ON_LEVEL);
//             relay_on = true;
//         } 
//         else if (event->data_len == 1 && strncmp(event->data, "0", 1) == 0) {
//             gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);
//             relay_on = false;
//         }
//         // 2. Xác thực QR Code JSON
//         else if (event->data_len > 11 && strncmp(event->data, "QR_SUCCESS:", 11) == 0) {
//             is_qr_msg = true;
//             int json_len = event->data_len - 11;
//             char *json_raw = strndup(event->data + 11, json_len);
            
//             cJSON *qr_json = cJSON_Parse(json_raw);
//             if (qr_json == NULL) {
//                 qr_error = true;
//                 error_detail = "JSON_PARSE_ERROR";
//             } else {
//                 cJSON *dev_id = cJSON_GetObjectItem(qr_json, "device_id");
//                 cJSON *secret = cJSON_GetObjectItem(qr_json, "secret");

//                 if (cJSON_IsString(dev_id) && cJSON_IsString(secret)) {
//                     if (strcmp(dev_id->valuestring, EXPECTED_DEVICE_ID) == 0 && 
//                         strcmp(secret->valuestring, EXPECTED_SECRET) == 0) {
//                         ESP_LOGW(TAG, "QR Verified! Granting access...");
//                         gpio_set_level(RELAY_GPIO, RELAY_ON_LEVEL);
//                         relay_on = true;
//                     } else {
//                         qr_error = true;
//                         error_detail = "WRONG_SECRET_OR_ID";
//                     }
//                 } else {
//                     qr_error = true;
//                     error_detail = "INVALID_JSON_STRUCTURE";
//                 }
//                 cJSON_Delete(qr_json);
//             }
//             free(json_raw);
//         }

//         // 3. Gửi phản hồi trạng thái về MQTT
//         cJSON *res = cJSON_CreateObject();
//         if (is_qr_msg) {
//             cJSON_AddStringToObject(res, "status", qr_error ? "FAILED" : "SUCCESS");
//             if (qr_error) cJSON_AddStringToObject(res, "error", error_detail);
//         } else {
//             cJSON_AddStringToObject(res, "status", "SUCCESS");
//         }
//         cJSON_AddBoolToObject(res, "relay_state", relay_on);
        
//         char *out = cJSON_PrintUnformatted(res);
//         esp_mqtt_client_publish(event->client, MQTT_TOPIC_PUB, out, 0, 1, 0);
//         free(out);
//         cJSON_Delete(res);
//     }
// }

// /* =====================================================
//  * ĐO DÒNG ĐIỆN & CÔNG SUẤT (ACS712)
//  * ===================================================== */
// static float read_current_rms(void) {
//     if (!relay_on) return 0.0f;
//     int raw, mv;
//     float sum_sq = 0;
//     int samples = 200;

//     for (int i = 0; i < samples; i++) {
//         adc_oneshot_read(adc_handle, ADC_CHANNEL, &raw);
//         if (adc_calibrated) adc_cali_raw_to_voltage(adc_cali, raw, &mv);
//         else mv = raw * 3300 / 4095;
        
//         float voltage = (float)mv - 1650.0f; // Điểm Offset ACS712
//         sum_sq += voltage * voltage;
//         esp_rom_delay_us(200); 
//     }
//     float v_rms = sqrtf(sum_sq / samples);
//     float current = v_rms / ACS_SENSITIVITY;
//     return (current < NOISE_THRESHOLD) ? 0.0f : current;
// }

// static void sensor_task(void *pv) {
//     // Khởi tạo ADC
//     adc_oneshot_unit_init_cfg_t unit_cfg = { .unit_id = ADC_UNIT };
//     adc_oneshot_new_unit(&unit_cfg, &adc_handle);
//     adc_oneshot_chan_cfg_t chan_cfg = { .bitwidth = ADC_BITWIDTH_DEFAULT, .atten = ADC_ATTEN };
//     adc_oneshot_config_channel(adc_handle, ADC_CHANNEL, &chan_cfg);
    
//     // Hiệu chuẩn ADC
//     adc_cali_curve_fitting_config_t cali_cfg = {
//         .unit_id = ADC_UNIT, .chan = ADC_CHANNEL, .atten = ADC_ATTEN, .bitwidth = ADC_BITWIDTH_DEFAULT,
//     };
//     if (adc_cali_create_scheme_curve_fitting(&cali_cfg, &adc_cali) == ESP_OK) adc_calibrated = true;

//     while (1) {
//         float I = read_current_rms();
//         float P = I * MAINS_VOLTAGE * POWER_FACTOR;

//         cJSON *root = cJSON_CreateObject();
//         cJSON_AddStringToObject(root, "device", "ESP32_QR_CONTROL");
//         cJSON_AddNumberToObject(root, "amp", roundf(I * 1000) / 1000.0);
//         cJSON_AddNumberToObject(root, "watt", roundf(P * 10) / 10.0);
//         cJSON_AddBoolToObject(root, "relay", relay_on);

//         char *json_string = cJSON_PrintUnformatted(root);
//         if (global_client != NULL) {
//             esp_mqtt_client_publish(global_client, MQTT_TOPIC_PUB, json_string, 0, 1, 0);
//         }
        
//         free(json_string);
//         cJSON_Delete(root);
//         vTaskDelay(pdMS_TO_TICKS(3000));
//     }
// }

// /* =====================================================
//  * APP MAIN
//  * ===================================================== */
// void app_main(void) {
//     // 1. Khởi tạo Flash (NVS)
//     esp_err_t ret = nvs_flash_init();
//     if (ret == ESP_ERR_NVS_NO_FREE_PAGES || ret == ESP_ERR_NVS_NEW_VERSION_FOUND) {
//         nvs_flash_erase();
//         nvs_flash_init();
//     }

//     // 2. Cấu hình Relay GPIO
//     gpio_config_t io = { .pin_bit_mask = 1ULL << RELAY_GPIO, .mode = GPIO_MODE_OUTPUT };
//     gpio_config(&io);
//     gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);

//     // 3. Khởi tạo WiFi
//     wifi_init();
    
//     // 4. Cấu hình & Chạy MQTT
//     esp_mqtt_client_config_t mqtt_cfg = { .broker.address.uri = ESP_MQTT_BROKER };
//     global_client = esp_mqtt_client_init(&mqtt_cfg);
//     esp_mqtt_client_register_event(global_client, ESP_EVENT_ANY_ID, mqtt_event_handler, NULL);
//     esp_mqtt_client_start(global_client);

//     // 5. Chạy Task đo cảm biến
//     xTaskCreate(sensor_task, "sensor_task", 4096, NULL, 5, NULL);
// }


// #include <stdio.h>
// #include <string.h>
// #include <math.h>

// #include "freertos/FreeRTOS.h"
// #include "freertos/task.h"
// #include "freertos/event_groups.h"

// #include "esp_wifi.h"
// #include "esp_event.h"
// #include "esp_log.h"
// #include "nvs_flash.h"

// #include "mqtt_client.h"
// #include "driver/gpio.h"
// #include "cJSON.h"

// #include "esp_adc/adc_oneshot.h"
// #include "esp_adc/adc_cali.h"
// #include "esp_adc/adc_cali_scheme.h"

// /* =====================================================
//  * CẤU HÌNH HỆ THỐNG
//  * ===================================================== */
// #define TAG "SMART_SWITCH"

// // WiFi & MQTT
// #define ESP_WIFI_SSID      "Exit"
// #define ESP_WIFI_PASS      "TAk0_NaMe_Ex1T"
// #define ESP_MQTT_BROKER    "mqtt://192.168.0.199:1883"
// #define MQTT_TOPIC_SUB     "home/relay"
// #define MQTT_TOPIC_PUB     "home/relay/status"

// // Hardware Pinout
// #define RELAY_GPIO         GPIO_NUM_8
// #define RELAY_ON_LEVEL     1
// #define RELAY_OFF_LEVEL    0

// // Cấu hình Sensor ACS712
// #define ADC_UNIT           ADC_UNIT_1
// #define ADC_CHANNEL        ADC_CHANNEL_3
// #define ADC_ATTEN          ADC_ATTEN_DB_12
// #define ACS_SENSITIVITY    185.0f      // 185mV/A cho module 5A
// #define NOISE_THRESHOLD    0.08f       
// #define MAINS_VOLTAGE      220.0f
// #define POWER_FACTOR       0.65f

// // THÔNG TIN QR CỐ ĐỊNH ĐỂ XÁC THỰC
// #define EXPECTED_DEVICE_ID "ESP32_01"
// #define EXPECTED_SECRET    "MINH_TAM_HUU_PHAT"

// /* =====================================================
//  * BIẾN TOÀN CỤC
//  * ===================================================== */
// static EventGroupHandle_t wifi_event_group;
// #define WIFI_CONNECTED_BIT BIT0

// static bool relay_on = false;
// static esp_mqtt_client_handle_t global_client = NULL;
// static adc_oneshot_unit_handle_t adc_handle;
// static adc_cali_handle_t adc_cali;
// static bool adc_calibrated = false;

// /* =====================================================
//  * XỬ LÝ WIFI
//  * ===================================================== */
// static void wifi_event_handler(void *arg, esp_event_base_t event_base, int32_t event_id, void *event_data) {
//     if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_START) esp_wifi_connect();
//     else if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_DISCONNECTED) esp_wifi_connect();
//     else if (event_base == IP_EVENT && event_id == IP_EVENT_STA_GOT_IP) xEventGroupSetBits(wifi_event_group, WIFI_CONNECTED_BIT);
// }

// static void wifi_init(void) {
//     wifi_event_group = xEventGroupCreate();
//     esp_netif_init();
//     esp_event_loop_create_default();
//     esp_netif_create_default_wifi_sta();
//     wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
//     esp_wifi_init(&cfg);
//     esp_event_handler_register(WIFI_EVENT, ESP_EVENT_ANY_ID, &wifi_event_handler, NULL);
//     esp_event_handler_register(IP_EVENT, IP_EVENT_STA_GOT_IP, &wifi_event_handler, NULL);
//     wifi_config_t wifi_config = { .sta = { .ssid = ESP_WIFI_SSID, .password = ESP_WIFI_PASS } };
//     esp_wifi_set_mode(WIFI_MODE_STA);
//     esp_wifi_set_config(WIFI_IF_STA, &wifi_config);
//     esp_wifi_start();
//     xEventGroupWaitBits(wifi_event_group, WIFI_CONNECTED_BIT, false, true, portMAX_DELAY);
//     ESP_LOGI(TAG, "WiFi Connected.");
// }

// /* =====================================================
//  * XỬ LÝ MQTT & XÁC THỰC QR JSON
//  * ===================================================== */
// static void mqtt_event_handler(void *arg, esp_event_base_t base, int32_t event_id, void *event_data) {
//     esp_mqtt_event_handle_t event = event_data;
//     if (event_id == MQTT_EVENT_CONNECTED) {
//         esp_mqtt_client_subscribe(event->client, MQTT_TOPIC_SUB, 1);
//     } 
//     else if (event_id == MQTT_EVENT_DATA) {
//         bool qr_error = false;
//         char *error_detail = "None";
//         bool is_qr_msg = false;

//         if (event->data_len == 1 && strncmp(event->data, "1", 1) == 0) {
//             gpio_set_level(RELAY_GPIO, RELAY_ON_LEVEL);
//             relay_on = true;
//         } 
//         else if (event->data_len == 1 && strncmp(event->data, "0", 1) == 0) {
//             gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);
//             relay_on = false;
//         }
//         else if (event->data_len > 11 && strncmp(event->data, "QR_SUCCESS:", 11) == 0) {
//             is_qr_msg = true;
//             int json_len = event->data_len - 11;
//             char *json_raw = strndup(event->data + 11, json_len);
            
//             cJSON *qr_json = cJSON_Parse(json_raw);
//             if (qr_json == NULL) {
//                 qr_error = true;
//                 error_detail = "JSON_PARSE_ERROR";
//             } else {
//                 cJSON *dev_id = cJSON_GetObjectItem(qr_json, "device_id");
//                 cJSON *secret = cJSON_GetObjectItem(qr_json, "secret");

//                 if (cJSON_IsString(dev_id) && cJSON_IsString(secret)) {
//                     if (strcmp(dev_id->valuestring, EXPECTED_DEVICE_ID) == 0 && 
//                         strcmp(secret->valuestring, EXPECTED_SECRET) == 0) {
//                         ESP_LOGW(TAG, "QR Verified! Granting access...");
//                         gpio_set_level(RELAY_GPIO, RELAY_ON_LEVEL);
//                         relay_on = true;
//                     } else {
//                         qr_error = true;
//                         error_detail = "WRONG_SECRET_OR_ID";
//                     }
//                 } else {
//                     qr_error = true;
//                     error_detail = "INVALID_JSON_STRUCTURE";
//                 }
//                 cJSON_Delete(qr_json);
//             }
//             free(json_raw);
//         }

//         cJSON *res = cJSON_CreateObject();
//         if (is_qr_msg) {
//             cJSON_AddStringToObject(res, "status", qr_error ? "FAILED" : "SUCCESS");
//             if (qr_error) cJSON_AddStringToObject(res, "error", error_detail);
//         } else {
//             cJSON_AddStringToObject(res, "status", "SUCCESS");
//         }
//         cJSON_AddBoolToObject(res, "relay_state", relay_on);
        
//         char *out = cJSON_PrintUnformatted(res);
//         esp_mqtt_client_publish(event->client, MQTT_TOPIC_PUB, out, 0, 1, 0);
//         free(out);
//         cJSON_Delete(res);
//     }
// }

// /* =====================================================
//  * ACS712 - ĐO DÒNG ĐIỆN & CÔNG SUẤT
//  * ===================================================== */
// static bool adc_calibration_init(void) {
//     adc_cali_curve_fitting_config_t cfg = {
//         .unit_id = ADC_UNIT,
//         .chan = ADC_CHANNEL,
//         .atten = ADC_ATTEN,
//         .bitwidth = ADC_BITWIDTH_DEFAULT,
//     };
//     return adc_cali_create_scheme_curve_fitting(&cfg, &adc_cali) == ESP_OK;
// }

// static float read_current_rms(void) {
//     if (!relay_on) return 0.0f; // OFF = 0 tuyệt đối

//     int raw, mv;
//     float offset_sum = 0;
//     int samples = 0;

//     /* Bước 1: Tính OFFSET động (Điểm không dòng điện) */
//     for (int i = 0; i < 100; i++) {
//         adc_oneshot_read(adc_handle, ADC_CHANNEL, &raw);
//         if (adc_calibrated) adc_cali_raw_to_voltage(adc_cali, raw, &mv);
//         else mv = raw * 3300 / 4095;

//         offset_sum += mv;
//         samples++;
//         vTaskDelay(pdMS_TO_TICKS(1));
//     }
//     float offset = offset_sum / samples;

//     /* Bước 2: Tính RMS dựa trên Offset vừa đo */
//     float sum_sq = 0;
//     samples = 0;
//     for (int i = 0; i < 100; i++) {
//         adc_oneshot_read(adc_handle, ADC_CHANNEL, &raw);
//         if (adc_calibrated) adc_cali_raw_to_voltage(adc_cali, raw, &mv);
//         else mv = raw * 3300 / 4095;

//         float diff = (float)mv - offset;
//         sum_sq += diff * diff;
//         samples++;
//         vTaskDelay(pdMS_TO_TICKS(1));
//     }

//     float v_rms = sqrtf(sum_sq / samples);
//     float current = v_rms / ACS_SENSITIVITY;

//     if (current < NOISE_THRESHOLD) current = 0;
//     return current;
// }

// static void sensor_task(void *pv) {
//     // Khởi tạo ADC Unit
//     adc_oneshot_unit_init_cfg_t unit_cfg = { .unit_id = ADC_UNIT };
//     adc_oneshot_new_unit(&unit_cfg, &adc_handle);

//     adc_oneshot_chan_cfg_t chan_cfg = {
//         .bitwidth = ADC_BITWIDTH_DEFAULT,
//         .atten = ADC_ATTEN
//     };
//     adc_oneshot_config_channel(adc_handle, ADC_CHANNEL, &chan_cfg);

//     // Hiệu chuẩn ADC
//     adc_calibrated = adc_calibration_init();

//     while (1) {
//         float I = read_current_rms();
//         float P = I * MAINS_VOLTAGE * POWER_FACTOR;

//         ESP_LOGI(TAG, "Relay %s | I=%.3fA | P=%.1fW", relay_on ? "ON" : "OFF", I, P);

//         cJSON *root = cJSON_CreateObject();
//         cJSON_AddStringToObject(root, "device", "ESP32_QR_CONTROL");
//         cJSON_AddNumberToObject(root, "amp", roundf(I * 1000) / 1000.0);
//         cJSON_AddNumberToObject(root, "watt", roundf(P * 10) / 10.0);
//         cJSON_AddBoolToObject(root, "relay", relay_on);

//         char *json_string = cJSON_PrintUnformatted(root);
//         if (global_client != NULL) {
//             esp_mqtt_client_publish(global_client, MQTT_TOPIC_PUB, json_string, 0, 1, 0);
//         }
        
//         free(json_string);
//         cJSON_Delete(root);
//         vTaskDelay(pdMS_TO_TICKS(2000)); // Gửi dữ liệu mỗi 2 giây
//     }
// }

// /* =====================================================
//  * APP MAIN
//  * ===================================================== */
// void app_main(void) {
//     esp_err_t ret = nvs_flash_init();
//     if (ret == ESP_ERR_NVS_NO_FREE_PAGES || ret == ESP_ERR_NVS_NEW_VERSION_FOUND) {
//         nvs_flash_erase();
//         nvs_flash_init();
//     }

//     gpio_config_t io = { .pin_bit_mask = 1ULL << RELAY_GPIO, .mode = GPIO_MODE_OUTPUT };
//     gpio_config(&io);
//     gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);

//     wifi_init();
    
//     esp_mqtt_client_config_t mqtt_cfg = { .broker.address.uri = ESP_MQTT_BROKER };
//     global_client = esp_mqtt_client_init(&mqtt_cfg);
//     esp_mqtt_client_register_event(global_client, ESP_EVENT_ANY_ID, mqtt_event_handler, NULL);
//     esp_mqtt_client_start(global_client);

//     xTaskCreate(sensor_task, "sensor_task", 4096, NULL, 5, NULL);
// // }

// #include <stdio.h>
// #include <string.h>
// #include <math.h>

// #include "freertos/FreeRTOS.h"
// #include "freertos/task.h"
// #include "freertos/event_groups.h"

// #include "esp_wifi.h"
// #include "esp_event.h"
// #include "esp_log.h"
// #include "nvs_flash.h"
// #include "esp_rom_sys.h"

// #include "mqtt_client.h"
// #include "driver/gpio.h"
// #include "cJSON.h"

// #include "esp_adc/adc_oneshot.h"
// #include "esp_adc/adc_cali.h"
// #include "esp_adc/adc_cali_scheme.h"

// /* =====================================================
//  * CẤU HÌNH HỆ THỐNG
//  * ===================================================== */
// #define TAG "SMART_SWITCH"

// // WiFi & MQTT
// #define ESP_WIFI_SSID      "Exit"
// #define ESP_WIFI_PASS      "TAk0_NaMe_Ex1T"
// #define ESP_MQTT_BROKER    "mqtt://192.168.0.199:1883"
// #define MQTT_TOPIC_SUB     "home/relay"
// #define MQTT_TOPIC_PUB     "home/relay/status"

// // Hardware Pinout
// #define RELAY_GPIO         GPIO_NUM_8
// #define RELAY_ON_LEVEL     1
// #define RELAY_OFF_LEVEL    0

// // Cấu hình Sensor ACS712
// #define ADC_UNIT           ADC_UNIT_1
// #define ADC_CHANNEL        ADC_CHANNEL_3
// #define ADC_ATTEN          ADC_ATTEN_DB_12
// #define ACS_SENSITIVITY    185.0f      // 185mV/A cho module 5A
// #define NOISE_THRESHOLD    0.05f       
// #define MAINS_VOLTAGE      220.0f
// #define POWER_FACTOR       0.65f

// // THÔNG TIN QR CỐ ĐỊNH ĐỂ XÁC THỰC
// #define EXPECTED_DEVICE_ID "ESP32_01"
// #define EXPECTED_SECRET    "MINH_TAM_HUU_PHAT"

// /* =====================================================
//  * BIẾN TOÀN CỤC
//  * ===================================================== */
// static EventGroupHandle_t wifi_event_group;
// #define WIFI_CONNECTED_BIT BIT0

// static bool relay_on = false;
// static esp_mqtt_client_handle_t global_client = NULL;
// static adc_oneshot_unit_handle_t adc_handle;
// static adc_cali_handle_t adc_cali;
// static bool adc_calibrated = false;

// /* =====================================================
//  * XỬ LÝ WIFI
//  * ===================================================== */
// static void wifi_event_handler(void *arg, esp_event_base_t event_base, int32_t event_id, void *event_data) {
//     if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_START) esp_wifi_connect();
//     else if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_DISCONNECTED) esp_wifi_connect();
//     else if (event_base == IP_EVENT && event_id == IP_EVENT_STA_GOT_IP) xEventGroupSetBits(wifi_event_group, WIFI_CONNECTED_BIT);
// }

// static void wifi_init(void) {
//     wifi_event_group = xEventGroupCreate();
//     esp_netif_init();
//     esp_event_loop_create_default();
//     esp_netif_create_default_wifi_sta();
//     wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
//     esp_wifi_init(&cfg);
//     esp_event_handler_register(WIFI_EVENT, ESP_EVENT_ANY_ID, &wifi_event_handler, NULL);
//     esp_event_handler_register(IP_EVENT, IP_EVENT_STA_GOT_IP, &wifi_event_handler, NULL);
//     wifi_config_t wifi_config = { .sta = { .ssid = ESP_WIFI_SSID, .password = ESP_WIFI_PASS } };
//     esp_wifi_set_mode(WIFI_MODE_STA);
//     esp_wifi_set_config(WIFI_IF_STA, &wifi_config);
//     esp_wifi_start();
//     xEventGroupWaitBits(wifi_event_group, WIFI_CONNECTED_BIT, false, true, portMAX_DELAY);
// }

// /* =====================================================
//  * XỬ LÝ MQTT & XÁC THỰC
//  * ===================================================== */
// static void mqtt_event_handler(void *arg, esp_event_base_t base, int32_t event_id, void *event_data) {
//     esp_mqtt_event_handle_t event = event_data;
//     if (event_id == MQTT_EVENT_CONNECTED) {
//         esp_mqtt_client_subscribe(event->client, MQTT_TOPIC_SUB, 1);
//     } 
//     else if (event_id == MQTT_EVENT_DATA) {
//         bool qr_msg = false;
//         bool qr_error = false;
//         char *error_detail = "None";

//         // Xử lý lệnh cơ bản "1" hoặc "0"
//         if (event->data_len == 1) {
//             if (strncmp(event->data, "1", 1) == 0) {
//                 gpio_set_level(RELAY_GPIO, RELAY_ON_LEVEL);
//                 relay_on = true;
//             } else if (strncmp(event->data, "0", 1) == 0) {
//                 gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);
//                 relay_on = false;
//             }
//         }
//         // Xử lý QR qua JSON
//         else if (event->data_len > 11 && strncmp(event->data, "QR_SUCCESS:", 11) == 0) {
//             qr_msg = true;
//             cJSON *qr_json = cJSON_ParseWithLength(event->data + 11, event->data_len - 11);
//             if (qr_json) {
//                 cJSON *dev_id = cJSON_GetObjectItem(qr_json, "device_id");
//                 cJSON *secret = cJSON_GetObjectItem(qr_json, "secret");

//                 if (cJSON_IsString(dev_id) && cJSON_IsString(secret)) {
//                     if (strcmp(dev_id->valuestring, EXPECTED_DEVICE_ID) == 0 && 
//                         strcmp(secret->valuestring, EXPECTED_SECRET) == 0) {
//                         gpio_set_level(RELAY_GPIO, RELAY_ON_LEVEL);
//                         relay_on = true;
//                     } else {
//                         qr_error = true; error_detail = "AUTH_FAILED";
//                     }
//                 } else {
//                     qr_error = true; error_detail = "INVALID_FORMAT";
//                 }
//                 cJSON_Delete(qr_json);
//             } else {
//                 qr_error = true; error_detail = "JSON_PARSE_ERR";
//             }
//         }

//         // Gửi xác nhận phản hồi
//         cJSON *res = cJSON_CreateObject();
//         cJSON_AddStringToObject(res, "status", qr_error ? "FAILED" : "SUCCESS");
//         cJSON_AddBoolToObject(res, "relay_state", relay_on);
//         if (qr_msg && qr_error) cJSON_AddStringToObject(res, "error", error_detail);
        
//         char *out = cJSON_PrintUnformatted(res);
//         esp_mqtt_client_publish(event->client, MQTT_TOPIC_PUB, out, 0, 1, 0);
//         free(out);
//         cJSON_Delete(res);
//     }
// }

// /* =====================================================
//  * ACS712 - ĐO RMS
//  * ===================================================== */
// static float read_current_rms(void) {
//     if (!relay_on) return 0.0f;

//     int raw, mv;
//     float offset_sum = 0;
//     const int samples = 200; // Tăng mẫu để mượt hơn

//     // Bước 1: Tính Offset tĩnh/động
//     for (int i = 0; i < samples; i++) {
//         adc_oneshot_read(adc_handle, ADC_CHANNEL, &raw);
//         if (adc_calibrated) adc_cali_raw_to_voltage(adc_cali, raw, &mv);
//         else mv = raw * 3300 / 4095;
//         offset_sum += mv;
//         esp_rom_delay_us(500); // Lấy mẫu nhanh
//     }
//     float offset = offset_sum / samples;

//     // Bước 2: Tính RMS
//     float sum_sq = 0;
//     for (int i = 0; i < samples; i++) {
//         adc_oneshot_read(adc_handle, ADC_CHANNEL, &raw);
//         if (adc_calibrated) adc_cali_raw_to_voltage(adc_cali, raw, &mv);
//         else mv = raw * 3300 / 4095;

//         float diff = (float)mv - offset;
//         sum_sq += diff * diff;
//         esp_rom_delay_us(500);
//     }

//     float v_rms = sqrtf(sum_sq / samples);
//     float current = v_rms / ACS_SENSITIVITY;

//     return (current < NOISE_THRESHOLD) ? 0.0f : current;
// }



// /* =====================================================
//  * SENSOR TASK
//  * ===================================================== */
// static void sensor_task(void *pv) {
//     adc_oneshot_unit_init_cfg_t unit_cfg = { .unit_id = ADC_UNIT };
//     adc_oneshot_new_unit(&unit_cfg, &adc_handle);
//     adc_oneshot_chan_cfg_t chan_cfg = { .bitwidth = ADC_BITWIDTH_DEFAULT, .atten = ADC_ATTEN };
//     adc_oneshot_config_channel(adc_handle, ADC_CHANNEL, &chan_cfg);
    
//     // Khởi tạo hiệu chuẩn
//     adc_cali_curve_fitting_config_t cali_cfg = {
//         .unit_id = ADC_UNIT, .chan = ADC_CHANNEL, .atten = ADC_ATTEN, .bitwidth = ADC_BITWIDTH_DEFAULT,
//     };
//     if (adc_cali_create_scheme_curve_fitting(&cali_cfg, &adc_cali) == ESP_OK) adc_calibrated = true;

//     while (1) {
//         float I = read_current_rms();
//         float P = I * MAINS_VOLTAGE * POWER_FACTOR;

//         cJSON *root = cJSON_CreateObject();
//         cJSON_AddStringToObject(root, "device", EXPECTED_DEVICE_ID);
//         cJSON_AddNumberToObject(root, "amp", roundf(I * 1000) / 1000.0);
//         cJSON_AddNumberToObject(root, "watt", roundf(P * 10) / 10.0);
//         cJSON_AddBoolToObject(root, "relay", relay_on);

//         char *json_string = cJSON_PrintUnformatted(root);
//         if (global_client) esp_mqtt_client_publish(global_client, MQTT_TOPIC_PUB, json_string, 0, 1, 0);
        
//         free(json_string);
//         cJSON_Delete(root);
//         vTaskDelay(pdMS_TO_TICKS(2000));
//     }
// }

// void app_main(void) {
//     esp_err_t ret = nvs_flash_init();
//     if (ret == ESP_ERR_NVS_NO_FREE_PAGES || ret == ESP_ERR_NVS_NEW_VERSION_FOUND) {
//         nvs_flash_erase(); nvs_flash_init();
//     }

//     gpio_config_t io = { .pin_bit_mask = 1ULL << RELAY_GPIO, .mode = GPIO_MODE_OUTPUT };
//     gpio_config(&io);
//     gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);

//     wifi_init();
    
//     esp_mqtt_client_config_t mqtt_cfg = { .broker.address.uri = ESP_MQTT_BROKER };
//     global_client = esp_mqtt_client_init(&mqtt_cfg);
//     esp_mqtt_client_register_event(global_client, ESP_EVENT_ANY_ID, mqtt_event_handler, NULL);
//     esp_mqtt_client_start(global_client);

//     xTaskCreate(sensor_task, "sensor_task", 4096, NULL, 5, NULL);
// }






































// #include <stdio.h>
// #include <string.h>
// #include <math.h>

// #include "freertos/FreeRTOS.h"
// #include "freertos/task.h"
// #include "freertos/event_groups.h"

// #include "esp_wifi.h"
// #include "esp_event.h"
// #include "esp_log.h"
// #include "nvs_flash.h"
// #include "esp_rom_sys.h"
// #include <esp_http_server.h>

// #include "mqtt_client.h"
// #include "driver/gpio.h"
// #include "cJSON.h"

// #include "esp_adc/adc_oneshot.h"
// #include "esp_adc/adc_cali.h"
// #include "esp_adc/adc_cali_scheme.h"

// /* =====================================================
//  * CẤU HÌNH HỆ THỐNG
//  * ===================================================== */
// #define TAG "SMART_SWITCH"

// // WiFi & MQTT
// #define ESP_WIFI_SSID      "Exit"
// #define ESP_WIFI_PASS      "TAk0_NaMe_Ex1T"
// #define ESP_MQTT_BROKER    "mqtt://192.168.0.199:1883"
// #define MQTT_TOPIC_SUB     "home/relay"
// #define MQTT_TOPIC_PUB     "home/relay/status"

// // Hardware Pinout
// #define RELAY_GPIO         GPIO_NUM_8
// #define RELAY_ON_LEVEL     1
// #define RELAY_OFF_LEVEL    0

// // Cấu hình Sensor ACS712
// #define ADC_UNIT           ADC_UNIT_1
// #define ADC_CHANNEL        ADC_CHANNEL_3
// #define ADC_ATTEN          ADC_ATTEN_DB_12
// #define ACS_SENSITIVITY    185.0f      // 185mV/A cho module 5A
// #define NOISE_THRESHOLD    0.05f       
// #define MAINS_VOLTAGE      220.0f
// #define POWER_FACTOR       0.65f

// // THÔNG TIN QR CỐ ĐỊNH ĐỂ XÁC THỰC
// #define EXPECTED_DEVICE_ID "ESP32_01"
// #define EXPECTED_SECRET    "MINH_TAM_HUU_PHAT"

// /* =====================================================
//  * BIẾN TOÀN CỤC
//  * ===================================================== */
// static EventGroupHandle_t wifi_event_group;
// #define WIFI_CONNECTED_BIT BIT0

// static bool relay_on = false;
// static esp_mqtt_client_handle_t global_client = NULL;
// static adc_oneshot_unit_handle_t adc_handle;
// static adc_cali_handle_t adc_cali;
// static bool adc_calibrated = false;

// /* =====================================================
//  * XỬ LÝ WIFI
//  * ===================================================== */
// static void wifi_event_handler(void *arg, esp_event_base_t event_base, int32_t event_id, void *event_data) {
//     if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_START) esp_wifi_connect();
//     else if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_DISCONNECTED) esp_wifi_connect();
//     else if (event_base == IP_EVENT && event_id == IP_EVENT_STA_GOT_IP) xEventGroupSetBits(wifi_event_group, WIFI_CONNECTED_BIT);
// }

// static void wifi_init(void) {
//     wifi_event_group = xEventGroupCreate();
//     esp_netif_init();
//     esp_event_loop_create_default();
//     esp_netif_create_default_wifi_sta();
//     wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
//     esp_wifi_init(&cfg);
//     esp_event_handler_register(WIFI_EVENT, ESP_EVENT_ANY_ID, &wifi_event_handler, NULL);
//     esp_event_handler_register(IP_EVENT, IP_EVENT_STA_GOT_IP, &wifi_event_handler, NULL);
//     wifi_config_t wifi_config = { .sta = { .ssid = ESP_WIFI_SSID, .password = ESP_WIFI_PASS } };
//     esp_wifi_set_mode(WIFI_MODE_STA);
//     esp_wifi_set_config(WIFI_IF_STA, &wifi_config);
//     esp_wifi_start();
//     xEventGroupWaitBits(wifi_event_group, WIFI_CONNECTED_BIT, false, true, portMAX_DELAY);
// }

// /* =====================================================
//  * XỬ LÝ MQTT & XÁC THỰC
//  * ===================================================== */
// static void mqtt_event_handler(void *arg, esp_event_base_t base, int32_t event_id, void *event_data) {
//     esp_mqtt_event_handle_t event = event_data;
//     if (event_id == MQTT_EVENT_CONNECTED) {
//         esp_mqtt_client_subscribe(event->client, MQTT_TOPIC_SUB, 1);
//     } 
//     else if (event_id == MQTT_EVENT_DATA) {
//         bool qr_msg = false;
//         bool qr_error = false;
//         char *error_detail = "None";

//         // Xử lý lệnh cơ bản "1" hoặc "0"
//         if (event->data_len == 1) {
//             if (strncmp(event->data, "1", 1) == 0) {
//                 gpio_set_level(RELAY_GPIO, RELAY_ON_LEVEL);
//                 relay_on = true;
//             } else if (strncmp(event->data, "0", 1) == 0) {
//                 gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);
//                 relay_on = false;
//             }
//         }
//         // Xử lý QR qua JSON
//         else if (event->data_len > 11 && strncmp(event->data, "QR_SUCCESS:", 11) == 0) {
//             qr_msg = true;
//             cJSON *qr_json = cJSON_ParseWithLength(event->data + 11, event->data_len - 11);
//             if (qr_json) {
//                 cJSON *dev_id = cJSON_GetObjectItem(qr_json, "device_id");
//                 cJSON *secret = cJSON_GetObjectItem(qr_json, "secret");

//                 if (cJSON_IsString(dev_id) && cJSON_IsString(secret)) {
//                     if (strcmp(dev_id->valuestring, EXPECTED_DEVICE_ID) == 0 && 
//                         strcmp(secret->valuestring, EXPECTED_SECRET) == 0) {
//                         gpio_set_level(RELAY_GPIO, RELAY_ON_LEVEL);
//                         relay_on = true;
//                     } else {
//                         qr_error = true; error_detail = "AUTH_FAILED";
//                     }
//                 } else {
//                     qr_error = true; error_detail = "INVALID_FORMAT";
//                 }
//                 cJSON_Delete(qr_json);
//             } else {
//                 qr_error = true; error_detail = "JSON_PARSE_ERR";
//             }
//         }

//         // Gửi xác nhận phản hồi
//         cJSON *res = cJSON_CreateObject();
//         cJSON_AddStringToObject(res, "status", qr_error ? "FAILED" : "SUCCESS");
//         cJSON_AddBoolToObject(res, "relay_state", relay_on);
//         if (qr_msg && qr_error) cJSON_AddStringToObject(res, "error", error_detail);
        
//         char *out = cJSON_PrintUnformatted(res);
//         esp_mqtt_client_publish(event->client, MQTT_TOPIC_PUB, out, 0, 1, 0);
//         free(out);
//         cJSON_Delete(res);
//     }
// }

// /* =====================================================
//  * ACS712 - ĐO RMS
//  * ===================================================== */
// static float read_current_rms(void) {
//     if (!relay_on) return 0.0f;

//     int raw, mv;
//     float offset_sum = 0;
//     const int samples = 200; // Tăng mẫu để mượt hơn

//     // Bước 1: Tính Offset tĩnh/động
//     for (int i = 0; i < samples; i++) {
//         adc_oneshot_read(adc_handle, ADC_CHANNEL, &raw);
//         if (adc_calibrated) adc_cali_raw_to_voltage(adc_cali, raw, &mv);
//         else mv = raw * 3300 / 4095;
//         offset_sum += mv;
//         esp_rom_delay_us(500); // Lấy mẫu nhanh
//     }
//     float offset = offset_sum / samples;

//     // Bước 2: Tính RMS
//     float sum_sq = 0;
//     for (int i = 0; i < samples; i++) {
//         adc_oneshot_read(adc_handle, ADC_CHANNEL, &raw);
//         if (adc_calibrated) adc_cali_raw_to_voltage(adc_cali, raw, &mv);
//         else mv = raw * 3300 / 4095;

//         float diff = (float)mv - offset;
//         sum_sq += diff * diff;
//         esp_rom_delay_us(500);
//     }

//     float v_rms = sqrtf(sum_sq / samples);
//     float current = v_rms / ACS_SENSITIVITY;

//     return (current < NOISE_THRESHOLD) ? 0.0f : current;
// }



// /* =====================================================
//  * SENSOR TASK
//  * ===================================================== */
// static void sensor_task(void *pv) {
//     adc_oneshot_unit_init_cfg_t unit_cfg = { .unit_id = ADC_UNIT };
//     adc_oneshot_new_unit(&unit_cfg, &adc_handle);
//     adc_oneshot_chan_cfg_t chan_cfg = { .bitwidth = ADC_BITWIDTH_DEFAULT, .atten = ADC_ATTEN };
//     adc_oneshot_config_channel(adc_handle, ADC_CHANNEL, &chan_cfg);
    
//     // Khởi tạo hiệu chuẩn
//     adc_cali_curve_fitting_config_t cali_cfg = {
//         .unit_id = ADC_UNIT, .chan = ADC_CHANNEL, .atten = ADC_ATTEN, .bitwidth = ADC_BITWIDTH_DEFAULT,
//     };
//     if (adc_cali_create_scheme_curve_fitting(&cali_cfg, &adc_cali) == ESP_OK) adc_calibrated = true;

//     while (1) {
//         float I = read_current_rms();
//         float P = I * MAINS_VOLTAGE * POWER_FACTOR;

//         cJSON *root = cJSON_CreateObject();
//         cJSON_AddStringToObject(root, "device", EXPECTED_DEVICE_ID);
//         cJSON_AddNumberToObject(root, "amp", roundf(I * 1000) / 1000.0);
//         cJSON_AddNumberToObject(root, "watt", roundf(P * 10) / 10.0);
//         cJSON_AddBoolToObject(root, "relay", relay_on);

//         char *json_string = cJSON_PrintUnformatted(root);
//         if (global_client) esp_mqtt_client_publish(global_client, MQTT_TOPIC_PUB, json_string, 0, 1, 0);
        
//         free(json_string);
//         cJSON_Delete(root);
//         vTaskDelay(pdMS_TO_TICKS(2000));
//     }
// }

// void app_main(void) {
//     esp_err_t ret = nvs_flash_init();
//     if (ret == ESP_ERR_NVS_NO_FREE_PAGES || ret == ESP_ERR_NVS_NEW_VERSION_FOUND) {
//         nvs_flash_erase(); nvs_flash_init();
//     }

//     gpio_config_t io = { .pin_bit_mask = 1ULL << RELAY_GPIO, .mode = GPIO_MODE_OUTPUT };
//     gpio_config(&io);
//     gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);

//     wifi_init();
    
//     esp_mqtt_client_config_t mqtt_cfg = { .broker.address.uri = ESP_MQTT_BROKER };
//     global_client = esp_mqtt_client_init(&mqtt_cfg);
//     esp_mqtt_client_register_event(global_client, ESP_EVENT_ANY_ID, mqtt_event_handler, NULL);
//     esp_mqtt_client_start(global_client);

//     xTaskCreate(sensor_task, "sensor_task", 4096, NULL, 5, NULL);
// }




// #include <stdio.h>
// #include <string.h>
// #include <math.h>

// #include "freertos/FreeRTOS.h"
// #include "freertos/task.h"
// #include "freertos/event_groups.h"

// #include "esp_wifi.h" 
// #include "esp_event.h"
// #include "esp_log.h"
// #include "nvs_flash.h"
// #include "esp_rom_sys.h"
// #include <esp_http_server.h> // Thư viện HTTP Server

// #include "mqtt_client.h"
// #include "driver/gpio.h"
// #include "cJSON.h" 
// // Nếu build vẫn báo lỗi file, hãy thử đổi thành: #include "json/cJSON.h"

// #include "esp_adc/adc_oneshot.h"
// #include "esp_adc/adc_cali.h"
// #include "esp_adc/adc_cali_scheme.h"

// /* =====================================================
//  * CẤU HÌNH HỆ THỐNG
//  * ===================================================== */
// #define TAG "SMART_SWITCH"

// // WiFi & MQTT
// #define ESP_WIFI_SSID      "Exit"
// #define ESP_WIFI_PASS      "TAk0_NaMe_Ex1T"
// #define ESP_MQTT_BROKER    "mqtt://192.168.0.199:1883"
// #define MQTT_TOPIC_SUB     "home/relay"
// #define MQTT_TOPIC_PUB     "home/relay/status"

// // Hardware Pinout
// #define RELAY_GPIO         GPIO_NUM_8
// #define RELAY_ON_LEVEL     1
// #define RELAY_OFF_LEVEL    0

// // Cấu hình Sensor ACS712
// #define ADC_UNIT           ADC_UNIT_1
// #define ADC_CHANNEL        ADC_CHANNEL_3
// #define ADC_ATTEN          ADC_ATTEN_DB_12
// #define ACS_SENSITIVITY    185.0f      // 185mV/A cho module 5A
// #define NOISE_THRESHOLD    0.05f       
// #define MAINS_VOLTAGE      220.0f
// #define POWER_FACTOR       0.65f

// // THÔNG TIN XÁC THỰC
// #define EXPECTED_DEVICE_ID "ESP32_01"
// #define EXPECTED_SECRET    "MINH_TAM_HUU_PHAT"

// /* =====================================================
//  * BIẾN TOÀN CỤC
//  * ===================================================== */
// static EventGroupHandle_t wifi_event_group;
// #define WIFI_CONNECTED_BIT BIT0

// static bool relay_on = false;
// static esp_mqtt_client_handle_t global_client = NULL;
// static adc_oneshot_unit_handle_t adc_handle;
// static adc_cali_handle_t adc_cali;
// static bool adc_calibrated = false;

// /* =====================================================
//  * XỬ LÝ WIFI
//  * ===================================================== */
// static void wifi_event_handler(void *arg, esp_event_base_t event_base, int32_t event_id, void *event_data) {
//     if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_START) esp_wifi_connect();
//     else if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_DISCONNECTED) esp_wifi_connect();
//     else if (event_base == IP_EVENT && event_id == IP_EVENT_STA_GOT_IP) xEventGroupSetBits(wifi_event_group, WIFI_CONNECTED_BIT);
// }

// static void wifi_init(void) {
//     wifi_event_group = xEventGroupCreate();
//     esp_netif_init();
//     esp_event_loop_create_default();
//     esp_netif_create_default_wifi_sta();
//     wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
//     esp_wifi_init(&cfg);
//     esp_event_handler_register(WIFI_EVENT, ESP_EVENT_ANY_ID, &wifi_event_handler, NULL);
//     esp_event_handler_register(IP_EVENT, IP_EVENT_STA_GOT_IP, &wifi_event_handler, NULL);
//     wifi_config_t wifi_config = { .sta = { .ssid = ESP_WIFI_SSID, .password = ESP_WIFI_PASS } };
//     esp_wifi_set_mode(WIFI_MODE_STA);
//     esp_wifi_set_config(WIFI_IF_STA, &wifi_config);
//     esp_wifi_start();
//     xEventGroupWaitBits(wifi_event_group, WIFI_CONNECTED_BIT, false, true, portMAX_DELAY);
// }

// /* =====================================================
//  * ACS712 - ĐO RMS
//  * ===================================================== */
// static float read_current_rms(void) {
//     if (!relay_on) return 0.0f;
//     int raw, mv;
//     float offset_sum = 0;
//     const int samples = 100;

//     for (int i = 0; i < samples; i++) {
//         adc_oneshot_read(adc_handle, ADC_CHANNEL, &raw);
//         if (adc_calibrated) adc_cali_raw_to_voltage(adc_cali, raw, &mv);
//         else mv = raw * 3300 / 4095;
//         offset_sum += mv;
//         esp_rom_delay_us(500);
//     }
//     float offset = offset_sum / samples;

//     float sum_sq = 0;
//     for (int i = 0; i < samples; i++) {
//         adc_oneshot_read(adc_handle, ADC_CHANNEL, &raw);
//         if (adc_calibrated) adc_cali_raw_to_voltage(adc_cali, raw, &mv);
//         else mv = raw * 3300 / 4095;
//         float diff = (float)mv - offset;
//         sum_sq += diff * diff;
//         esp_rom_delay_us(500);
//     }
//     float v_rms = sqrtf(sum_sq / samples);
//     float current = v_rms / ACS_SENSITIVITY;
//     return (current < NOISE_THRESHOLD) ? 0.0f : current;
// }

// /* =====================================================
//  * HTTP SERVER HANDLER (Dành cho Postman)
//  * ===================================================== */
// static esp_err_t status_get_handler(httpd_req_t *req) {
//     float I = read_current_rms();
//     float P = I * MAINS_VOLTAGE * POWER_FACTOR;

//     cJSON *root = cJSON_CreateObject();
//     cJSON_AddStringToObject(root, "device", EXPECTED_DEVICE_ID);
//     cJSON_AddNumberToObject(root, "amp", roundf(I * 1000) / 1000.0);
//     cJSON_AddNumberToObject(root, "watt", roundf(P * 10) / 10.0);
//     cJSON_AddBoolToObject(root, "relay", relay_on);

//     const char *json_string = cJSON_PrintUnformatted(root);
//     httpd_resp_set_type(req, "application/json");
//     httpd_resp_send(req, json_string, HTTPD_RESP_USE_STRLEN);

//     free((void*)json_string);
//     cJSON_Delete(root);
//     return ESP_OK;
// }

// void start_webserver(void) {
//     httpd_handle_t server = NULL;
//     httpd_config_t config = HTTPD_DEFAULT_CONFIG();
//     if (httpd_start(&server, &config) == ESP_OK) {
//         httpd_uri_t status_uri = {
//             .uri      = "/status",
//             .method   = HTTP_GET,
//             .handler  = status_get_handler,
//             .user_ctx = NULL
//         };
//         httpd_register_uri_handler(server, &status_uri);
//         ESP_LOGI(TAG, "HTTP Server started on port 80");
//     }
// }

// /* =====================================================
//  * XỬ LÝ MQTT
//  * ===================================================== */
// static void mqtt_event_handler(void *arg, esp_event_base_t base, int32_t event_id, void *event_data) {
//     esp_mqtt_event_handle_t event = event_data;
//     if (event_id == MQTT_EVENT_CONNECTED) {
//         esp_mqtt_client_subscribe(event->client, MQTT_TOPIC_SUB, 1);
//     } 
//     else if (event_id == MQTT_EVENT_DATA) {
//         if (event->data_len == 1) {
//             if (strncmp(event->data, "1", 1) == 0) {
//                 gpio_set_level(RELAY_GPIO, RELAY_ON_LEVEL);
//                 relay_on = true;
//             } else if (strncmp(event->data, "0", 1) == 0) {
//                 gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);
//                 relay_on = false;
//             }
//         }
//         // ... (Giữ nguyên logic QR_SUCCESS cũ của bạn ở đây nếu cần)
//     }
// }

// /* =====================================================
//  * SENSOR TASK
//  * ===================================================== */
// static void sensor_task(void *pv) {
//     adc_oneshot_unit_init_cfg_t unit_cfg = { .unit_id = ADC_UNIT };
//     adc_oneshot_new_unit(&unit_cfg, &adc_handle);
//     adc_oneshot_chan_cfg_t chan_cfg = { .bitwidth = ADC_BITWIDTH_DEFAULT, .atten = ADC_ATTEN };
//     adc_oneshot_config_channel(adc_handle, ADC_CHANNEL, &chan_cfg);
    
//     adc_cali_curve_fitting_config_t cali_cfg = {
//         .unit_id = ADC_UNIT, .chan = ADC_CHANNEL, .atten = ADC_ATTEN, .bitwidth = ADC_BITWIDTH_DEFAULT,
//     };
//     if (adc_cali_create_scheme_curve_fitting(&cali_cfg, &adc_cali) == ESP_OK) adc_calibrated = true;

//     while (1) {
//         float I = read_current_rms();
//         float P = I * MAINS_VOLTAGE * POWER_FACTOR;

//         cJSON *root = cJSON_CreateObject();
//         cJSON_AddStringToObject(root, "device", EXPECTED_DEVICE_ID);
//         cJSON_AddNumberToObject(root, "amp", roundf(I * 1000) / 1000.0);
//         cJSON_AddNumberToObject(root, "watt", roundf(P * 10) / 10.0);
//         cJSON_AddBoolToObject(root, "relay", relay_on);

//         char *json_string = cJSON_PrintUnformatted(root);
//         if (global_client) esp_mqtt_client_publish(global_client, MQTT_TOPIC_PUB, json_string, 0, 1, 0);
        
//         free(json_string);
//         cJSON_Delete(root);
//         vTaskDelay(pdMS_TO_TICKS(2000));
//     }
// }

// void app_main(void) {
//     esp_err_t ret = nvs_flash_init();
//     if (ret == ESP_ERR_NVS_NO_FREE_PAGES || ret == ESP_ERR_NVS_NEW_VERSION_FOUND) {
//         nvs_flash_erase(); nvs_flash_init();
//     }

//     gpio_config_t io = { .pin_bit_mask = 1ULL << RELAY_GPIO, .mode = GPIO_MODE_OUTPUT };
//     gpio_config(&io);
//     gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);

//     wifi_init();
//     start_webserver(); // Khởi chạy Web Server song song
    
//     esp_mqtt_client_config_t mqtt_cfg = { .broker.address.uri = ESP_MQTT_BROKER };
//     global_client = esp_mqtt_client_init(&mqtt_cfg);
//     esp_mqtt_client_register_event(global_client, ESP_EVENT_ANY_ID, mqtt_event_handler, NULL);
//     esp_mqtt_client_start(global_client);

//     xTaskCreate(sensor_task, "sensor_task", 4096, NULL, 5, NULL);
// }















#include <stdio.h>
#include <string.h>
#include <math.h>

#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "freertos/event_groups.h"

#include "esp_wifi.h" 
#include "esp_event.h"
#include "esp_log.h"
#include "nvs_flash.h"
#include "esp_rom_sys.h"
#include <esp_http_server.h> 

#include "mqtt_client.h"
#include "driver/gpio.h"
#include "cJSON.h" 

#include "esp_adc/adc_oneshot.h"
#include "esp_adc/adc_cali.h"
#include "esp_adc/adc_cali_scheme.h"

/* =====================================================
 * CẤU HÌNH HỆ THỐNG
 * ===================================================== */
#define TAG "SMART_SWITCH"

// #define ESP_WIFI_SSID      "Exit"
// #define ESP_WIFI_PASS      "TAk0_NaMe_Ex1T"
// #define ESP_MQTT_BROKER    "mqtt://192.168.0.198:1883"

#define ESP_WIFI_SSID      "Redmi Note 14"
#define ESP_WIFI_PASS      "v5nfb4khiegpwig"
#define ESP_MQTT_BROKER    "mqtt://10.74.96.136:1883"
#define MQTT_TOPIC_SUB     "home/relay"
#define MQTT_TOPIC_PUB     "home/relay/status"
// 

#define RELAY_GPIO         GPIO_NUM_8
#define RELAY_ON_LEVEL     1
#define RELAY_OFF_LEVEL    0

#define ADC_UNIT           ADC_UNIT_1
#define ADC_CHANNEL        ADC_CHANNEL_3
#define ADC_ATTEN          ADC_ATTEN_DB_12
#define ACS_SENSITIVITY    185.0f      // 185mV/A cho module 5A
#define NOISE_THRESHOLD    0.05f       
#define V_RMS_LOWER_LIMIT  15.0f       // Ngưỡng nhiễu điện áp (mV) - Dưới mức này coi như bằng 0
#define MAINS_VOLTAGE      220.0f
#define POWER_FACTOR       0.65f

#define EXPECTED_DEVICE_ID "ESP32_01"
#define EXPECTED_SECRET    "MINH_TAM_HUU_PHAT"

/* =====================================================
 * BIẾN TOÀN CỤC
 * ===================================================== */
static EventGroupHandle_t wifi_event_group;
#define WIFI_CONNECTED_BIT BIT0

static bool relay_on = false;
static esp_mqtt_client_handle_t global_client = NULL;
static adc_oneshot_unit_handle_t adc_handle;
static adc_cali_handle_t adc_cali;
static bool adc_calibrated = false;

/* =====================================================
 * XỬ LÝ WIFI
 * ===================================================== */
static void wifi_event_handler(void *arg, esp_event_base_t event_base, int32_t event_id, void *event_data) {
    if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_START) esp_wifi_connect();
    else if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_DISCONNECTED) esp_wifi_connect();
    else if (event_base == IP_EVENT && event_id == IP_EVENT_STA_GOT_IP) xEventGroupSetBits(wifi_event_group, WIFI_CONNECTED_BIT);
}

static void wifi_init(void) {
    wifi_event_group = xEventGroupCreate();
    esp_netif_init();
    esp_event_loop_create_default();
    esp_netif_create_default_wifi_sta();
    wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
    esp_wifi_init(&cfg);
    esp_event_handler_register(WIFI_EVENT, ESP_EVENT_ANY_ID, &wifi_event_handler, NULL);
    esp_event_handler_register(IP_EVENT, IP_EVENT_STA_GOT_IP, &wifi_event_handler, NULL);
    wifi_config_t wifi_config = { .sta = { .ssid = ESP_WIFI_SSID, .password = ESP_WIFI_PASS } };
    esp_wifi_set_mode(WIFI_MODE_STA);
    esp_wifi_set_config(WIFI_IF_STA, &wifi_config);
    esp_wifi_start();
    xEventGroupWaitBits(wifi_event_group, WIFI_CONNECTED_BIT, false, true, portMAX_DELAY);
}

/* =====================================================
 * ACS712 - ĐO RMS & LỌC NHIỄU
 * ===================================================== */
static float read_current_rms(void) {
    if (!relay_on) return 0.0f; // Nếu relay tắt, dòng luôn bằng 0

    int raw, mv;
    float offset_sum = 0;
    const int samples = 150; // Tăng mẫu để trung bình chính xác hơn

    // Lấy điểm trung bình (Zero Current Offset)
    for (int i = 0; i < samples; i++) {
        adc_oneshot_read(adc_handle, ADC_CHANNEL, &raw);
        if (adc_calibrated) adc_cali_raw_to_voltage(adc_cali, raw, &mv);
        else mv = raw * 3300 / 4095;
        offset_sum += mv;
        esp_rom_delay_us(200);
    }
    float offset = offset_sum / samples;

    // Tính tổng bình phương độ lệch
    float sum_sq = 0;
    for (int i = 0; i < samples; i++) {
        adc_oneshot_read(adc_handle, ADC_CHANNEL, &raw);
        if (adc_calibrated) adc_cali_raw_to_voltage(adc_cali, raw, &mv);
        else mv = raw * 3300 / 4095;
        float diff = (float)mv - offset;
        sum_sq += diff * diff;
        esp_rom_delay_us(200);
    }
    
    float v_rms = sqrtf(sum_sq / samples);

    // BỔ SUNG: Nếu điện áp nhiễu dưới ngưỡng cho phép, trả về 0 Ampe
    if (v_rms < V_RMS_LOWER_LIMIT) return 0.0f;

    float current = v_rms / ACS_SENSITIVITY;
    return (current < NOISE_THRESHOLD) ? 0.0f : current;
}

/* =====================================================
 * HTTP SERVER HANDLER
 * ===================================================== */
static esp_err_t status_get_handler(httpd_req_t *req) {
    float I = read_current_rms();
    float P = (I > 0) ? (I * MAINS_VOLTAGE * POWER_FACTOR) : 0.0f;

    cJSON *root = cJSON_CreateObject();
    cJSON_AddStringToObject(root, "device", EXPECTED_DEVICE_ID);
    cJSON_AddNumberToObject(root, "amp", (I < 0.001f) ? 0 : roundf(I * 1000) / 1000.0);
    cJSON_AddNumberToObject(root, "watt", (P < 0.1f) ? 0 : roundf(P * 10) / 10.0);
    cJSON_AddBoolToObject(root, "relay", relay_on);

    const char *json_string = cJSON_PrintUnformatted(root);
    httpd_resp_set_type(req, "application/json");
    httpd_resp_send(req, json_string, HTTPD_RESP_USE_STRLEN);

    free((void*)json_string);
    cJSON_Delete(root);
    return ESP_OK;
}

void start_webserver(void) {
    httpd_handle_t server = NULL;
    httpd_config_t config = HTTPD_DEFAULT_CONFIG();
    if (httpd_start(&server, &config) == ESP_OK) {
        httpd_uri_t status_uri = {
            .uri      = "/status",
            .method   = HTTP_GET,
            .handler  = status_get_handler,
            .user_ctx = NULL
        };
        httpd_register_uri_handler(server, &status_uri);
        ESP_LOGI(TAG, "HTTP Server started on port 80");
    }
}

/* =====================================================
 * XỬ LÝ MQTT
 * ===================================================== */
static void mqtt_event_handler(void *arg, esp_event_base_t base, int32_t event_id, void *event_data) {
    esp_mqtt_event_handle_t event = event_data;
    if (event_id == MQTT_EVENT_CONNECTED) {
        esp_mqtt_client_subscribe(event->client, MQTT_TOPIC_SUB, 1);
    } 
    else if (event_id == MQTT_EVENT_DATA) {
        if (event->data_len >= 1) {
            if (strncmp(event->data, "1", 1) == 0) {
                gpio_set_level(RELAY_GPIO, RELAY_ON_LEVEL);
                relay_on = true;
            } else if (strncmp(event->data, "0", 1) == 0) {
                gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);
                relay_on = false;
            }
        }
    }
}

/* =====================================================
 * SENSOR TASK (BỔ SUNG HOÀN THIỆN)
 * ===================================================== */
static void sensor_task(void *pv) {
    adc_oneshot_unit_init_cfg_t unit_cfg = { .unit_id = ADC_UNIT };
    adc_oneshot_new_unit(&unit_cfg, &adc_handle);
    adc_oneshot_chan_cfg_t chan_cfg = { .bitwidth = ADC_BITWIDTH_DEFAULT, .atten = ADC_ATTEN };
    adc_oneshot_config_channel(adc_handle, ADC_CHANNEL, &chan_cfg);
    
    adc_cali_curve_fitting_config_t cali_cfg = {
        .unit_id = ADC_UNIT, .chan = ADC_CHANNEL, .atten = ADC_ATTEN, .bitwidth = ADC_BITWIDTH_DEFAULT,
    };
    if (adc_cali_create_scheme_curve_fitting(&cali_cfg, &adc_cali) == ESP_OK) adc_calibrated = true;

    while (1) {
        float I = read_current_rms();
        float P = (I > 0) ? (I * MAINS_VOLTAGE * POWER_FACTOR) : 0.0f;

        cJSON *root = cJSON_CreateObject();
        cJSON_AddStringToObject(root, "device", EXPECTED_DEVICE_ID);
        cJSON_AddNumberToObject(root, "amp", roundf(I * 1000) / 1000.0);
        cJSON_AddNumberToObject(root, "watt", roundf(P * 10) / 10.0);
        cJSON_AddBoolToObject(root, "relay", relay_on);

        char *json_string = cJSON_PrintUnformatted(root);
        if (global_client) {
            esp_mqtt_client_publish(global_client, MQTT_TOPIC_PUB, json_string, 0, 1, 0);
        }
        
        free(json_string);
        cJSON_Delete(root);
        vTaskDelay(pdMS_TO_TICKS(2000));
    }
}

// void app_main(void) {
//     esp_err_t ret = nvs_flash_init();
//     if (ret == ESP_ERR_NVS_NO_FREE_PAGES || ret == ESP_ERR_NVS_NEW_VERSION_FOUND) {
//         nvs_flash_erase(); nvs_flash_init();
//     }

//     gpio_config_t io = { .pin_bit_mask = 1ULL << RELAY_GPIO, .mode = GPIO_MODE_OUTPUT };
//     gpio_config(&io);
//     gpio_set_level(RELAY_GPIO, RELAY_OFF_LEVEL);

//     wifi_init();
//     start_webserver(); 
    
//     esp_mqtt_client_config_t mqtt_cfg = { .broker.address.uri = ESP_MQTT_BROKER };
//     global_client = esp_mqtt_client_init(&mqtt_cfg);
//     esp_mqtt_client_register_event(global_client, ESP_EVENT_ANY_ID, mqtt_event_handler, NULL);
//     esp_mqtt_client_start(global_client);

//     xTaskCreate(sensor_task, "sensor_task", 4096, NULL, 5, NULL);
// }
void app_main(void) {
    esp_err_t ret = nvs_flash_init();
    if (ret == ESP_ERR_NVS_NO_FREE_PAGES || ret == ESP_ERR_NVS_NEW_VERSION_FOUND) {
        nvs_flash_erase(); nvs_flash_init();
    }

    /* =====================================================
     * CẤU HÌNH RELAY KHỞI ĐỘNG LÀ 1 (ON)
     * ===================================================== */
    gpio_config_t io = { 
        .pin_bit_mask = 1ULL << RELAY_GPIO, 
        .mode = GPIO_MODE_OUTPUT,
        .pull_up_en = GPIO_PULLUP_DISABLE,
        .pull_down_en = GPIO_PULLDOWN_DISABLE,
        .intr_type = GPIO_INTR_DISABLE
    };
    gpio_config(&io);

    // Thay đổi từ RELAY_OFF_LEVEL thành RELAY_ON_LEVEL
    gpio_set_level(RELAY_GPIO, RELAY_ON_LEVEL); 
    relay_on = true; // Cập nhật biến trạng thái để sensor_task bắt đầu đo ngay

    /* ===================================================== */

    wifi_init();
    start_webserver(); 
    
    esp_mqtt_client_config_t mqtt_cfg = { .broker.address.uri = ESP_MQTT_BROKER };
    global_client = esp_mqtt_client_init(&mqtt_cfg);
    esp_mqtt_client_register_event(global_client, ESP_EVENT_ANY_ID, mqtt_event_handler, NULL);
    esp_mqtt_client_start(global_client);

    xTaskCreate(sensor_task, "sensor_task", 4096, NULL, 5, NULL);
}       