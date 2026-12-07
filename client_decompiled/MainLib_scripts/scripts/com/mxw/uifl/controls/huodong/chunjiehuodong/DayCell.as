package com.mxw.uifl.controls.huodong.chunjiehuodong
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   
   public class DayCell extends Sprite
   {
      
      private var _unEnableBg:Sprite;
      
      private var _curBg:Sprite;
      
      private var _enableBg:Sprite;
      
      private var _txt:MGlowLabel;
      
      private var _qianDaoIcon:Sprite;
      
      private var _dateInfo:DateInfo;
      
      public function DayCell()
      {
         super();
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_NoSelectBg") as Class;
         this._unEnableBg = new _loc1_() as Sprite;
         addChild(this._unEnableBg);
         var _loc2_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_Numbg") as Class;
         this._enableBg = new _loc2_() as Sprite;
         addChild(this._enableBg);
         var _loc3_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_SelectBg") as Class;
         this._curBg = new _loc3_() as Sprite;
         addChild(this._curBg);
         var _loc4_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_DuiGou") as Class;
         this._qianDaoIcon = new _loc4_() as Sprite;
         this._qianDaoIcon.x = (60 - 36) / 2;
         this._qianDaoIcon.y = 5;
         addChild(this._qianDaoIcon);
         this._txt = new MGlowLabel();
         this._txt.adjustContent = false;
         this._txt.setSize(59,25);
         this._txt.setPosition(0,5);
         this._txt.align = "center";
         this._txt.fontSize = 16;
         this._txt.color = UIConfig.UI_WHITE;
         addChild(this._txt);
      }
      
      public function get qiaoDao() : Boolean
      {
         return this._qianDaoIcon.visible;
      }
      
      public function setUnEnable() : void
      {
         this.resetStats();
         this._unEnableBg.visible = true;
      }
      
      public function setQiaoDao() : void
      {
         this._qianDaoIcon.visible = true;
      }
      
      private function resetStats() : void
      {
         this._unEnableBg.visible = this._enableBg.visible = this._curBg.visible = this._qianDaoIcon.visible = false;
      }
      
      public function setEnable() : void
      {
         this.resetStats();
         this._enableBg.visible = true;
      }
      
      public function setDate(param1:String) : void
      {
         this._txt.text = param1;
      }
      
      public function set dateInfo(param1:DateInfo) : void
      {
         this._dateInfo = param1;
      }
      
      public function destroy() : void
      {
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function get dateInfo() : DateInfo
      {
         return this._dateInfo;
      }
      
      public function setCurDay() : void
      {
         this.resetStats();
         this._curBg.visible = true;
      }
   }
}

