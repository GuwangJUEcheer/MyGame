package com.mxw.uifl.controls.rouQuan
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class RouQuanTiShengWindow extends MUIComponent
   {
      
      private var _timeId:int;
      
      private var _zhuFuBar:MBar;
      
      private var _contentBg:DisplayObject;
      
      private var _closeBtn:MButton3;
      
      private var _cfg:Object;
      
      private var _tiShengBtn:MButton3;
      
      private var _descField:TextArea2;
      
      public var closeFun:Function;
      
      private var _requireField:TextArea2;
      
      private var _autoTiShengBtn:MButton3;
      
      private var _itemCell:ItemCaiLiaoBox;
      
      private var _isAutoTiSheng:Boolean;
      
      public function RouQuanTiShengWindow()
      {
         super();
      }
      
      public function onRouQuan_stageupResult(param1:int, param2:Boolean) : void
      {
         if(param1 == 1)
         {
            clearTimeout(this._timeId);
         }
         else if(this._isAutoTiSheng)
         {
            setTimeout(this.tiShengRouQuan,800);
         }
      }
      
      private function clearTimeOut() : void
      {
         this._autoTiShengBtn.selected = false;
         this._isAutoTiSheng = false;
         this._autoTiShengBtn.text = LangUtil.get("TISHENG_TONGSHU_WINDOW_ZIDONGTISHENG");
         clearTimeout(this._timeId);
      }
      
      public function updateZhuFuValue(param1:int) : void
      {
         this._zhuFuBar.setData(param1,this._zhuFuBar.total);
      }
      
      private function autoTiShengHandler(param1:MouseEvent) : void
      {
         var _loc2_:FamillyPopUpWindow = null;
         if(!this._autoTiShengBtn.selected)
         {
            if(this.canTiSheng())
            {
               _loc2_ = FamillyPopUpWindow.popUpWindow(LangUtil.get("ROUQUAN_AUTO_TISHENG_PROMPT"),null,this.sureToAutoTiSheng);
               _loc2_.windowWidth = 320;
            }
            else
            {
               API.ui.addNotice(CN.replaceString(LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_1"),StringTool.getItemString(this._cfg.needItemId)));
            }
         }
         else
         {
            this.clearTimeOut();
         }
      }
      
      private function onItemDataChanged(param1:Event) : void
      {
         this.validateItem();
      }
      
      private function canTiSheng() : Boolean
      {
         var _loc1_:int = int(API.dataCenter.isBagExistItem(this._cfg.needItemId));
         var _loc2_:int = 0;
         if(this._cfg.hasOwnProperty("fakeItemId"))
         {
            _loc2_ = int(API.dataCenter.isBagExistItem(this._cfg.fakeItemId));
         }
         if(_loc1_ >= this._cfg.needItemCnt || _loc2_ > 0)
         {
            return true;
         }
         return false;
      }
      
      private function tiShengRouQuan(param1:Boolean = true) : void
      {
         if(!this._cfg || !RouQuanManager.getInstance().canTiSheng)
         {
            return;
         }
         if(this.canTiSheng())
         {
            API.client.requestRouQuan_StageUp();
         }
         else if(param1)
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("ROUQUAN_TISHENG_PROMPT"),StringTool.getItemString(this._cfg.needItemId)));
            this.clearTimeOut();
         }
         else
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_1"),StringTool.getItemString(this._cfg.needItemId)));
         }
      }
      
      private function validateItem() : void
      {
         if(!this._cfg)
         {
            return;
         }
         var _loc1_:int = int(API.dataCenter.isBagExistItem(this._cfg.needItemId));
         this._itemCell.itemCell.label = _loc1_ + "";
         if(_loc1_ < this._cfg.needItemCnt)
         {
            this._itemCell.applyGrayFilter();
         }
         else
         {
            this._itemCell.applyGrayFilter(false);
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
         this._itemCell = new ItemCaiLiaoBox(true);
         this._itemCell.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         this._itemCell.width = 60;
         addChild(this._itemCell);
         this._zhuFuBar = new MBarExpF();
         this._zhuFuBar.width = 120;
         this._zhuFuBar.setLabelWidth(66);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = UIConfig.UI_ORANGE;
         _loc1_.bold = false;
         _loc1_.font = LangUtil.get("COMMON_FONT");
         this._zhuFuBar.labelFormat = _loc1_;
         this._zhuFuBar.labelText = LangUtil.get("TISHENG_TONGSHU_WINDOW_TISHENG_ZHUFUZHI");
         this._zhuFuBar.x = this._itemCell.x + this._itemCell.width;
         this._zhuFuBar.y = this._itemCell.y + 20;
         addChild(this._zhuFuBar);
         this._descField = new TextArea2();
         this._descField.hasGlow = true;
         this._descField.paddingH = this._descField.paddingV = 0;
         this._descField.setSize(230,90);
         this._descField.setPosition(this._zhuFuBar.x,this._zhuFuBar.y + 20);
         addChild(this._descField);
         this._requireField = new TextArea2();
         this._requireField.hasGlow = true;
         this._requireField.paddingH = this._descField.paddingV = 0;
         this._requireField.setSize(136,60);
         this._requireField.setPosition(this._descField.x + this._descField.width + UIConfig.BORDER_GAP,this._zhuFuBar.y);
         addChild(this._requireField);
         this._tiShengBtn = new MButtonF();
         this._tiShengBtn.width = UIConfig.btn_width_four;
         this._tiShengBtn.text = LangUtil.get("PETLAYERTAB_KAS_SHI_TI_SHI_BUTTON_NAME");
         this._tiShengBtn.x = this._requireField.x;
         this._tiShengBtn.y = this._requireField.y + this._requireField.height;
         addChild(this._tiShengBtn);
         this._tiShengBtn.addEventListener(MouseEvent.CLICK,this.tiShengHandler);
         this._autoTiShengBtn = new MButtonF();
         this._autoTiShengBtn.width = UIConfig.btn_width_four;
         this._autoTiShengBtn.text = LangUtil.get("TISHENG_TONGSHU_WINDOW_ZIDONGTISHENG");
         this._autoTiShengBtn.x = this._tiShengBtn.x + this._tiShengBtn.width + UIConfig.CONTENT_GAP;
         this._autoTiShengBtn.y = this._tiShengBtn.y;
         addChild(this._autoTiShengBtn);
         this._autoTiShengBtn.addEventListener(MouseEvent.CLICK,this.autoTiShengHandler);
      }
      
      public function updateView() : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"RouQuan");
         this._cfg = ObjectAccessor.getFromObject(_loc1_,["stage" + (RouQuanManager.getInstance().rouQuanStage + 1),"stageUp"]);
         if(this._cfg)
         {
            this._itemCell.itemCell.itemData = ItemFactory.createSingleItem(this._cfg.needItemId);
            this._itemCell.label.text = StringTool.getItemString(this._cfg.needItemId);
            _loc2_ = RouQuanManager.getInstance().zhuFu;
            this._zhuFuBar.setData(_loc2_,this._cfg.zhufu_show);
            _loc3_ = CN.replaceString(LangUtil.get("TISHITONGSHU_PANEL_TISHI_TEXT"),this._cfg.zhufu_min,this._cfg.zhufu_max,this._cfg.zhufu_max);
            _loc3_ += "\r<font color=\'#ff0000\'>" + LangUtil.get("TISHENGTONGSHU_ZHUFUZHI") + "</font>";
            _loc3_ += "\r" + CN.replaceString(LangUtil.get("ROUQUAN_TISHENG_ITEM_DESC"),StringTool.getItemString(this._cfg.needItemId));
            this._descField.htmlText = _loc3_;
            this._requireField.htmlText = CN.replaceString(LangUtil.get("TISHENG_TONGSHU_WINDOW_NOTICE_2"),StringTool.getItemString(this._cfg.needItemId),this._cfg.needItemCnt,this._cfg.prob);
            this.validateItem();
            EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
         }
      }
      
      private function closeWindowHandler(param1:MouseEvent) : void
      {
         this.destroy();
         if(this.closeFun != null)
         {
            this.closeFun();
         }
      }
      
      private function sureToAutoTiSheng(param1:Object) : void
      {
         this._autoTiShengBtn.selected = true;
         this._isAutoTiSheng = true;
         this._autoTiShengBtn.text = LangUtil.get("ROUQUAN_STOP_TISHENG");
         this.tiShengRouQuan(true);
      }
      
      public function destroy() : void
      {
         this.clearTimeOut();
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
      }
      
      private function tiShengHandler(param1:MouseEvent) : void
      {
         this.clearTimeOut();
         this.tiShengRouQuan(false);
      }
   }
}

