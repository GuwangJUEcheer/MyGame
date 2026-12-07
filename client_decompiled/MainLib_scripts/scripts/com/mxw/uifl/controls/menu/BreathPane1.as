package com.mxw.uifl.controls.menu
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.BiGuanWindowEvent;
   import com.mxw.uifl.utils.KeyUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   
   public class BreathPane1 extends Sprite
   {
      
      public var biGuanExpBtn:MButton3;
      
      public var guaJiBtn:MButton3;
      
      public var practiseBtn:MButton3;
      
      public var breathBar:MBar;
      
      private var toolTipDic:Dictionary;
      
      public var petBtn:MButton3;
      
      public function BreathPane1()
      {
         super();
         this.practiseBtn = BaseUtil.getButtonBySkin(CN.PRACTISEBTN2_SKIN);
         this.practiseBtn.y = 15;
         this.practiseBtn.x = 0;
         addChild(this.practiseBtn);
         this.petBtn = BaseUtil.getButtonBySkin(CN.PETBTN2_SKIN);
         this.petBtn.y = 15;
         this.petBtn.x = 18;
         addChild(this.petBtn);
         this.biGuanExpBtn = BaseUtil.getButtonBySkin(CN.BIGUANEXPBTN2_SKIN);
         this.biGuanExpBtn.y = 15;
         this.biGuanExpBtn.x = 45;
         addChild(this.biGuanExpBtn);
         this.guaJiBtn = BaseUtil.getButtonBySkin(CN.GUAJIBTN2_SKIN);
         this.guaJiBtn.y = 15;
         this.guaJiBtn.x = 63;
         addChild(this.guaJiBtn);
         this.breathBar.setToolTip(CN.CHARACTOR_BREATH);
         this.practiseBtn.addEventListener(MouseEvent.CLICK,this.__practise,false,0,true);
         this.petBtn.addEventListener(MouseEvent.CLICK,this.__pet,false,0,true);
         this.biGuanExpBtn.addEventListener(MouseEvent.CLICK,this.__biGuanExp,false,0,true);
         this.guaJiBtn.addEventListener(MouseEvent.CLICK,this.__guaJi,false,0,true);
         this.toolTipDic = new Dictionary();
         var _loc1_:Array = [this.practiseBtn,this.petBtn,this.biGuanExpBtn,this.guaJiBtn];
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            this.toolTipDic[KeyDef.MENU_PRACTISE_SHORTCUT_KEYS[_loc3_]] = MToolTipText.createToolTip(PopUpMananger.stage,_loc1_[_loc3_],CN.MENU_PRACTISE_BTN_TIP_TEXT[_loc3_] + "，" + CN.KEYBOARD_SHORTCUT_KEY);
            _loc3_++;
         }
      }
      
      private function __biGuanExp(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.showBiguanWindow();
         var _loc2_:BiGuanWindowEvent = new BiGuanWindowEvent(BiGuanWindowEvent.BIGUAN_GAIN);
         EventManager.dispatchEvent(_loc2_);
      }
      
      public function setData(param1:int) : void
      {
         this.breathBar.setData(param1,UIConfig.ZQ_MAX);
      }
      
      public function setToolTip(param1:Dictionary) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         for(_loc2_ in param1)
         {
            if(_loc2_ != 0 && Boolean(param1[_loc2_]))
            {
               _loc3_ = KeyDef.MENU_PRACTISE_SHORTCUT_KEYS.indexOf(param1[_loc2_].action);
               if(_loc3_ != -1 && Boolean(param1[_loc2_]))
               {
                  this.toolTipDic[param1[_loc2_].action].text = CN.MENU_PRACTISE_BTN_TIP_TEXT[_loc3_] + "，" + CN.KEYBOARD_SHORTCUT_KEY.substr(0,4) + "<font color=\"#00ff00\">" + KeyUtil.getKeyboardCellValue(int(_loc2_)).name + "</font>";
               }
            }
         }
      }
      
      private function __practise(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.healHandler.triggerHealState();
      }
      
      private function __guaJi(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.guajiHandler.isStart = !API.guajiHandler.isStart;
      }
      
      private function __pet(param1:MouseEvent) : void
      {
         API.petHandler.fuShenOrHuiShouPet();
      }
   }
}

