<template>
  <div class="forgot">
    <div class="forget-content">
      <el-form ref="forgotForm" v-if="active === 1"  :model="form" :rules="forgotRules" class="forgot-form">
        <h3 style="margin-top: 0;"> {{ t('forgot.title') }}</h3>
          <el-form-item prop="mobile">
            <el-input :prefix-icon="Cellphone" :placeholder="t('user.placeholder.mobile')"
                      size="large"
                      v-model="form.mobile"></el-input>
          </el-form-item>
          <el-form-item prop="mobileOtp">
            <el-input v-model="form.mobileOtp" size="large" :placeholder="t('forgot.placeholder.mobileOtp')"
                      @keyup.enter.native="onNextReset">
              <template #append>
                <el-button slot="append" @click="sendCode" :disabled="!canClick" class="send-btn">
                  {{ content }}
                </el-button>
              </template>
            </el-input>
          </el-form-item>
      </el-form>
      <el-form v-if="active === 3" :rules="passwordRules" :model="newPwdForm" ref="passwordForm" class="forgot-form">
        <h3 style="margin-top: 0;"> {{ t('forgot.setNew') }}</h3>
        <el-form-item prop="password" style="margin-bottom: 30px">
          <el-input v-model="newPwdForm.password"  size="large":placeholder="t('forgot.new')" show-password>
          </el-input>
        </el-form-item>
        <el-form-item prop="confirmPassword" >
          <el-input v-model="newPwdForm.confirmPassword" size="large" :placeholder="t('forgot.confirmNew')"  show-password>
          </el-input>
        </el-form-item>
      </el-form>
      <div class="subTtn">
        <el-button type="primary"
                       v-if="active === 1"
                       @click="onNextReset"
                       style="width: 100px"
                       class="button-account">{{ t('forgot.next') }}
        </el-button>
        <el-button type="primary" v-if="active === 3"
                       @click="confirm"
                       class="button-account"
                       style="width:100px">
              {{ t('text.submit') }}
        </el-button>
        <el-button class="button-account"
                   @click="backToLogin"
                   style="width: 100px;float: right;">
          {{ t('forgot.back') }}
        </el-button>
        <div style="margin-top: 20px;line-height: 26px" v-show="active === 1">
          <el-row>
            {{ t('forgot.mobileTi1') }}
          </el-row>
          <el-row class="mt5">
            {{ t('forgot.mobileTip2') }}
          </el-row>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import {Cellphone} from "@element-plus/icons-vue";
import {getPwdPolicy, sendSmsCode, setNewPassword, validateCaptcha} from "@/api/login.js";
import {validateFields, validatePass} from "@/api/commonApi.js"
import {useI18n} from "vue-i18n";

const {t} = useI18n();

const {proxy} = getCurrentInstance();

const data = reactive({
  form: {},
  forgotRules: {
    mobile: [
      {required: true, message: t('forgot.mobileEmpty'), trigger: "blur"},
      {pattern: /^1[3|4|5|6|7|8|9][0-9]\d{8}$/, message: t('user.rule.mobile'), trigger: ['blur', 'change']}
    ],
    mobileOtp: [
      {required: true, message: t('forgot.placeholder.mobileOtp'), trigger: 'blur'}
    ],
  },
  newPwdForm: {},
  passwordRules: {
    password: [
      {required: true, message: t('user.rule.pwd'), trigger: 'blur'},
      {
        validator: (rule, value, callback) => {
          validatePass(rule, value, callback, pwdPolicy.value);
        },
        trigger: ['blur', 'change']
      }
    ],
    confirmPassword: [
      {required: true, trigger: "blur", message: t('forgot.pwdAgain')},
      {required: true, validator: equalToPassword, trigger: ['blur', 'change']}
    ]
  }
});

const {form, forgotRules, newPwdForm, passwordRules} = toRefs(data);

//发送标识
const canClick = ref(true);
//发送提示语
const content = ref(t('forgot.sendCode'));

const active = ref(1);
const totalTime = ref(60);
//密码策略
const pwdPolicy = ref({})
//临时验证ID
const tempId = ref(undefined)

//60秒倒计时
function startCountdown() {
  let totalTimeTemp = totalTime.value;
  canClick.value = false;
  const countdownInterval = setInterval(() => {
    totalTimeTemp--;
    content.value = totalTimeTemp + t('forgot.waitAgain');
    if (totalTimeTemp < 0) {
      clearInterval(countdownInterval);
      //重新弹出滑动验证框
      content.value = t('forgot.sendAgain');
      totalTime.value = 60;
      canClick.value = true;
    }
  }, 1000);
}

function sendCode() {
  let fields = ['mobile']
  validateFields(proxy, fields, 'forgotForm').then((valid) => {
    if (valid) {
      let params = {
        mobile: form.value.mobile,
        otpType: 'forgot',
      }
      sendSmsCode(params).then(res => {
        if (res.code === 200) {
          proxy.$modal.msgSuccess(t('forgot.sendSuccess'))
          startCountdown(proxy);
        } else {
          proxy.$modal.msgError(res.message)
        }
      })
    }
  })
}

function onNextReset() {
  let params = {};
  let fieldsToValidate = ['mobile', 'mobileOtp'];
  params = {
    mobile: form.value.mobile,
    mobileOtp: form.value.mobileOtp,
    otpType: 'forgot'
  }

  validateFields(proxy, fieldsToValidate, 'forgotForm')
      .then((valid) => {
        if (valid) {
          return validateCaptcha(params);
        } else {
          throw new Error('Validation failed');
        }
      })
      .then((res) => {
        if (res.code === 200) {
          tempId.value = res.data;
          active.value = 3;
        } else {
          proxy.$modal.msgError(res.message);
        }
      })
      .catch((error) => {
      });
  active.value = 3;
}

function confirm() {
  let params = {
    password: newPwdForm.value.password,
    mobile: form.value.mobile,
    tempId: tempId.value
  };

  proxy.$refs['passwordForm'].validate((valid) => {
    if (valid) {
      setNewPassword(params).then(res => {
        if (res.code === 200) {
          proxy.$modal.msgSuccess(t('forgot.setSuccess'));
          backToLogin();
        } else {
          proxy.$modal.msgError(res.message);
        }
      })
    }
  })
}

function backToLogin() {
  proxy.$router.push("/login")
}

//获取密码策略
function passwordPolicy() {
  getPwdPolicy().then(res => {
    if (res.code === 200) {
      pwdPolicy.value = res.data;
    } else {
      proxy.$modal.msgError(t('profile.pwdPolicy'))
      backToLogin();
    }
  })
}

function equalToPassword(rule, value, callback) {
  if (value === '') {
    callback(new Error(t('forgot.pwdAgainInput')));
  } else if (newPwdForm.value.password !== value) {
    callback(new Error(t('forgot.notSame')));
  } else {
    callback();
  }
}

passwordPolicy();
</script>

<style lang="scss" scoped>
.forgot {
  position: relative;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: center;
  height: 100%;
  background-image: linear-gradient(25deg, #9cd5f2, #ffffff, #ffffff, #ffffff);
  background-position: 50% 0;
}


.forget-content {
  width: 650px;
  justify-content: center;
  border: 1px #e0e0e0 solid;
  border-radius: 4px;
  box-shadow: -3px -3px 20px 5px rgba(222, 222, 222, 0.2);
}

.forgot-form {
  border-radius: 8px;
  padding: 25px 25px 5px 25px;
  position: relative;
  color: #333333;
  .send-btn {
    color: #333333;
  }
}

.forgot-footer {
  display: flex;
  flex-direction: row;
  justify-content: space-between;
  margin-top: 20px;
  align-items: center;
}

.button-account {
  height: 36px;
  padding: 0;
}
.subTtn{
  padding: 0 25px;
  font-size: 14px;
  width: 100%;
  margin-bottom: 25px;
}
/* 针对宽度为768px或更小的设备 */
@media (max-width: 768px) {
  html{
    overflow: hidden;
  }
  body{
    overflow: hidden;
  }

  .forgot .forget-content {
    width: 100%;
    height: 100%;
    overflow: hidden;
    padding: 0;
  }
  .forget-content {
    border-radius: 35px;
    padding: 25px 25px 5px 25px;
    height: 100%;
    width: 100%;
    margin-top: 150px;
    overflow: hidden;
  }
  .forgot-form {
    padding: 25px 25px 5px 25px;
    border-radius: 8px;
    position: relative;
    color: #333333;
    width: 100%;
  }

}
</style>
