package com.mxw.uifl.controls.lunhuiyan
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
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
   
   public class LunHuiYanTiShengWindow extends MUIComponent
   {
      
      private var lunHuiYanPropInfo:LunHuiYanPropInfo = new LunHuiYanPropInfo();
      
      private var zhufu_show:int;
      
      private var _contentBg:DisplayObject;
      
      private var _closeBtn:MButton3;
      
      private var zhufu_min:int;
      
      private var tiShengJieDun:int;
      
      private var zhuFu:int;
      
      private var zhufu_max:int;
      
      private var _isAutoTiSheng:Boolean;
      
      private var needItemId:int;
      
      private var _zhuFuBar:MBar;
      
      private var needItemCnt:int;
      
      private var prob:int;
      
      private var _tiShengBtn:MButton3;
      
      private var _descField:TextArea2;
      
      public var closeFun:Function;
      
      private var _requireField:TextArea2;
      
      private var _itemCell:ItemCaiLiaoBox;
      
      private var _autoTiShengBtn:MButton3;
      
      private var _timeId:int;
      
      public function LunHuiYanTiShengWindow()
      {
         super();
      }
      
      public function updateZhuFuValue(param1:int) : void
      {
         this._zhuFuBar.setData(param1,this._zhuFuBar.total);
      }
      
      private function canTiSheng() : Boolean
      {
         var _loc1_:int = int(LunHuiYanManager.getInstance().allData["stage" + this.tiShengJieDun].fakeItemID);
         var _loc2_:int = int(API.dataCenter.isBagExistItem(this.needItemId));
         var _loc3_:int = 0;
         if(_loc1_ != 0)
         {
            _loc3_ = int(API.dataCenter.isBagExistItem(_loc1_));
         }
         if(_loc2_ >= this.needItemCnt || _loc3_ > 0)
         {
            return true;
         }
         return false;
      }
      
      public function updateView() : void
      {
         this.tiShengJieDun = LunHuiYanManager.getInstance().currJieShu + 1;
         this.needItemId = LunHuiYanManager.getInstance().allData["stage" + this.tiShengJieDun].needItemID;
         this.needItemCnt = LunHuiYanManager.getInstance().allData["stage" + this.tiShengJieDun].needItemCnt;
         this.prob = LunHuiYanManager.getInstance().allData["stage" + this.tiShengJieDun].prob;
         this._itemCell.itemCell.itemData = ItemFactory.createSingleItem(this.needItemId);
         this._itemCell.label.text = StringTool.getItemString(this.needItemId);
         this.zhuFu = LunHuiYanManager.getInstance().currZhuFu;
         this.zhufu_show = LunHuiYanManager.getInstance().allData["stage" + this.tiShengJieDun].zhuFuShow;
         this._zhuFuBar.setData(this.zhuFu,this.zhufu_show);
         this.zhufu_min = LunHuiYanManager.getInstance().allData["stage" + this.tiShengJieDun].zhuFuMin;
         this.zhufu_max = LunHuiYanManager.getInstance().allData["stage" + this.tiShengJieDun].zhuFuMax;
         var _loc1_:String = CN.replaceString(LangUtil.get("LUNHUIYAN_TISHENG_DESC"),this.zhufu_min,this.zhufu_max,this.zhufu_max);
         _loc1_ += "\r" + CN.replaceString(LangUtil.get("LUNHUIYAN_TISHENG_ITEM_DESC"),StringTool.getItemString(this.needItemId));
         this._descField.htmlText = _loc1_;
         this._requireField.htmlText = CN.replaceString(LangUtil.get("LUNHUIYAN_TISHENG_XUYAO"),StringTool.getItemString(this.needItemId),this.needItemCnt,this.prob);
         this.validateItem();
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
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
         this._itemCell.label.text = "-";
         addChild(this._itemCell);
         this._zhuFuBar = new MBarExpF();
         this._zhuFuBar.width = 120;
         this._zhuFuBar.setLabelWidth(66);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = UIConfig.UI_ORANGE;
         _loc1_.bold = false;
         _loc1_.font = LangUtil.get("COMMON_FONT");
         this._zhuFuBar.labelFormat = _loc1_;
         this._zhuFuBar.labelText = LangUtil.get("LUNHUIYAN_TISHENG_TUPOZHUFUZHI");
         this._zhuFuBar.x = this._itemCell.x + this._itemCell.width;
         this._zhuFuBar.y = this._itemCell.y + 20;
         addChild(this._zhuFuBar);
         this._descField = new TextArea2();
         this._descField.hasGlow = true;
         this._descField.paddingH = this._descField.paddingV = 0;
         this._descField.setSize(230,90);
         this._descField.setPosition(this._zhuFuBar.x,this._zhuFuBar.y + 20);
         this._descField.htmlText = LangUtil.get("LUNHUIYAN_TISHENG_DESC");
         addChild(this._descField);
         this._requireField = new TextArea2();
         this._requireField.hasGlow = true;
         this._requireField.paddingH = this._descField.paddingV = 0;
         this._requireField.setSize(136,60);
         this._requireField.setPosition(this._descField.x + this._descField.width + UIConfig.BORDER_GAP,this._zhuFuBar.y);
         this._requireField.htmlText = LangUtil.get("LUNHUIYAN_TISHENG_XUYAO");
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
      
      private function tiShengLunHuiYan(param1:Boolean = true) : void
      {
         if(this.canTiSheng())
         {
            API.client.requestLunHuiYan_StageUp();
         }
         else if(param1)
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("ROUQUAN_TISHENG_PROMPT"),StringTool.getItemString(this.needItemId)));
            this.clearTimeOut();
         }
         else
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_1"),StringTool.getItemString(this.needItemId)));
         }
      }
      
      public function onLunHuiYan_stageupResult(param1:int, param2:Boolean) : void
      {
         if(param1 == 1)
         {
            this.closeWindowHandler(null);
            clearTimeout(this._timeId);
         }
         else if(this._isAutoTiSheng)
         {
            this._timeId = setTimeout(this.tiShengLunHuiYan,800);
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
      
      private function clearTimeOut() : void
      {
         this._autoTiShengBtn.selected = false;
         this._isAutoTiSheng = false;
         this._autoTiShengBtn.text = LangUtil.get("TISHENG_TONGSHU_WINDOW_ZIDONGTISHENG");
         clearTimeout(this._timeId);
      }
      
      private function sureToAutoTiSheng(param1:Object) : void
      {
         this._autoTiShengBtn.selected = true;
         this._isAutoTiSheng = true;
         this._autoTiShengBtn.text = LangUtil.get("ROUQUAN_STOP_TISHENG");
         this.tiShengLunHuiYan(true);
      }
      
      private function onItemDataChanged(param1:Event) : void
      {
         this.validateItem();
      }
      
      private function tiShengHandler(param1:MouseEvent) : void
      {
         this.clearTimeOut();
         this.tiShengLunHuiYan(false);
      }
      
      private function autoTiShengHandler(param1:MouseEvent) : void
      {
         var _loc2_:FamillyPopUpWindow = null;
         if(!this._autoTiShengBtn.selected)
         {
            if(this.canTiSheng())
            {
               _loc2_ = FamillyPopUpWindow.popUpWindow(LangUtil.get("LUNHUIYAN_AUTO_TISHENG_PROMPT"),null,this.sureToAutoTiSheng);
               _loc2_.windowWidth = 320;
            }
            else
            {
               API.ui.addNotice(CN.replaceString(LangUtil.get("EQUIP_STRENGTH_FAIL_PROMPT_2_1"),StringTool.getItemString(this.needItemId)));
            }
         }
         else
         {
            this.clearTimeOut();
         }
      }
      
      private function validateItem() : void
      {
         if(this.needItemId <= 0)
         {
            return;
         }
         var _loc1_:int = int(API.dataCenter.isBagExistItem(this.needItemId));
         this._itemCell.itemCell.label = _loc1_ + "";
         if(_loc1_ < this.needItemCnt)
         {
            this._itemCell.applyGrayFilter();
         }
         else
         {
            this._itemCell.applyGrayFilter(false);
         }
      }
      
      public function destroy() : void
      {
         this.clearTimeOut();
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
      }
   }
}

