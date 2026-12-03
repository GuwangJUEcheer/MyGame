package com.mxw.uifl.controls.jieYin
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class JieYinTiShengWindow extends MUIComponent
   {
      
      private var _pic:MovieClip;
      
      private var _contentBg:DisplayObject;
      
      private var _closeBtn:MButton3;
      
      private var _cfg:Object;
      
      private var _tiShengBtn:MButton3;
      
      private var _shulianBar:MBarExpF;
      
      private var _descField:TextArea2;
      
      public var closeFun:Function;
      
      private var _requireField:TextArea2;
      
      private var _isAutoTiSheng:Boolean;
      
      private var _autoTiShengBtn:MButton3;
      
      private var _timeId:int;
      
      public function JieYinTiShengWindow()
      {
         super();
      }
      
      public function destroy() : void
      {
         this.clearTimeOut();
      }
      
      private function canTiSheng() : Boolean
      {
         if(API.dataCenter.stats.zq >= this._cfg.needZq)
         {
            return true;
         }
         return false;
      }
      
      private function autoTiShengHandler(param1:MouseEvent) : void
      {
         var _loc2_:FamillyPopUpWindow = null;
         if(!this._autoTiShengBtn.selected)
         {
            if(this.canTiSheng())
            {
               _loc2_ = FamillyPopUpWindow.popUpWindow(LangUtil.get("JIEYIN_AUTO_TISHENG_PROMPT"),null,this.sureToAutoTiSheng);
               _loc2_.windowWidth = 320;
            }
            else
            {
               API.ui.addNotice(LangUtil.get("JIEYIN_TISHENG_PROMPT"));
            }
         }
         else
         {
            this.clearTimeOut();
         }
      }
      
      private function tiShengJieYin(param1:Boolean = true) : void
      {
         if(!this._cfg || !JieYinManager.getInstance().canTiSheng)
         {
            return;
         }
         if(this.canTiSheng())
         {
            API.client.requestJieYin_EatUp();
         }
         else if(param1)
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("ROUQUAN_TISHENG_PROMPT"),LangUtil.get("CHARACTOR_BREATH")));
            this.clearTimeOut();
         }
         else
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_1"),LangUtil.get("CHARACTOR_BREATH")));
         }
      }
      
      override protected function createChildren() : void
      {
         setSize(446,146);
         setSkin(MYellow_background);
         this._contentBg = new MPane_background();
         this._contentBg.x = background.x + UIConfig.BORDER_GAP;
         this._contentBg.y = background.y + UIConfig.BORDER_GAP;
         this._contentBg.width = background.width - UIConfig.BORDER_GAP * 2;
         this._contentBg.height = background.height - UIConfig.BORDER_GAP * 2;
         addChild(this._contentBg);
         this._closeBtn = new MWindowCloseBtnF();
         this._closeBtn.x = background.width - this._closeBtn.width - UIConfig.BORDER_GAP;
         this._closeBtn.y = 4;
         addChild(this._closeBtn);
         this._closeBtn.addEventListener(MouseEvent.CLICK,this.closeWindowHandler);
         this._descField = new TextArea2();
         this._descField.hasGlow = true;
         this._descField.paddingH = this._descField.paddingV = 0;
         this._descField.setSize(410,150);
         this._descField.setPosition(8,8);
         this._descField.text = LangUtil.get("JIEYIN_TISHENG_DESC");
         addChild(this._descField);
         this._requireField = new TextArea2();
         this._requireField.hasGlow = true;
         this._requireField.paddingH = this._descField.paddingV = 0;
         this._requireField.setSize(200,80);
         this._requireField.setPosition(60 + UIConfig.BORDER_GAP,73);
         this._requireField.text = LangUtil.get("JIEYIN_TISHENG_NEED");
         addChild(this._requireField);
         var _loc1_:int = JieYinManager.getInstance().jieYinStage;
         _loc1_ = _loc1_ == 0 ? 1 : _loc1_;
         this._pic = PicTool.getJieYinIcon(_loc1_);
         addChild(this._pic);
         this._pic.x = 20;
         this._pic.y = 73;
         this._shulianBar = new MBarExpF();
         this._shulianBar.width = 120;
         this._shulianBar.setLabelWidth(66);
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.color = UIConfig.UI_ORANGE;
         _loc2_.bold = false;
         _loc2_.font = LangUtil.get("COMMON_FONT");
         this._shulianBar.labelFormat = _loc2_;
         this._shulianBar.labelText = LangUtil.get("TISHENG_JIEYIN_WINDOW_SHULIANZHI");
         this._shulianBar.x = 240;
         this._shulianBar.y = 80;
         addChild(this._shulianBar);
         this._tiShengBtn = new MButtonF();
         this._tiShengBtn.width = UIConfig.btn_width_four;
         this._tiShengBtn.text = LangUtil.get("PETLAYERTAB_KAS_SHI_TI_SHI_BUTTON_NAME");
         this._tiShengBtn.x = 100;
         this._tiShengBtn.y = _height - 30;
         addChild(this._tiShengBtn);
         this._tiShengBtn.addEventListener(MouseEvent.CLICK,this.tiShengHandler);
         this._autoTiShengBtn = new MButtonF();
         this._autoTiShengBtn.width = UIConfig.btn_width_four;
         this._autoTiShengBtn.text = LangUtil.get("TISHENG_TONGSHU_WINDOW_ZIDONGTISHENG");
         this._autoTiShengBtn.x = this._tiShengBtn.x + this._tiShengBtn.width + 100;
         this._autoTiShengBtn.y = this._tiShengBtn.y;
         addChild(this._autoTiShengBtn);
         this._autoTiShengBtn.addEventListener(MouseEvent.CLICK,this.autoTiShengHandler);
      }
      
      private function closeWindowHandler(param1:MouseEvent) : void
      {
         this.destroy();
         if(this.closeFun != null)
         {
            this.closeFun();
         }
      }
      
      public function onJieYin_stageupResult(param1:int) : void
      {
         if(param1 == 1)
         {
            clearTimeout(this._timeId);
            this.updateImg();
         }
         else if(this._isAutoTiSheng)
         {
            setTimeout(this.tiShengJieYin,800);
         }
      }
      
      public function updateView() : void
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"JieYin");
         this._cfg = ObjectAccessor.getFromObject(_loc1_,["stages","stage" + JieYinManager.getInstance().jieYinStage,"stageUp"]);
         if(this._cfg)
         {
            this._shulianBar.setData(JieYinManager.getInstance().jieYinCount,this._cfg.needPointCnt);
         }
      }
      
      private function sureToAutoTiSheng(param1:Object) : void
      {
         this._autoTiShengBtn.selected = true;
         this._isAutoTiSheng = true;
         this._autoTiShengBtn.text = LangUtil.get("ROUQUAN_STOP_TISHENG");
         this.tiShengJieYin(true);
      }
      
      private function tiShengHandler(param1:MouseEvent) : void
      {
         this.clearTimeOut();
         this.tiShengJieYin(false);
      }
      
      public function updateShuLianValue(param1:int) : void
      {
         this._shulianBar.setData(param1,this._shulianBar.total);
      }
      
      private function updateImg() : void
      {
         var _loc1_:int = JieYinManager.getInstance().jieYinStage;
         if(this._pic)
         {
            this._pic.parent.removeChild(this._pic);
            this._pic = PicTool.getJieYinIcon(_loc1_);
            addChild(this._pic);
         }
      }
      
      private function clearTimeOut() : void
      {
         this._autoTiShengBtn.selected = false;
         this._isAutoTiSheng = false;
         this._autoTiShengBtn.text = LangUtil.get("TISHENG_TONGSHU_WINDOW_ZIDONGTISHENG");
         clearTimeout(this._timeId);
      }
   }
}

