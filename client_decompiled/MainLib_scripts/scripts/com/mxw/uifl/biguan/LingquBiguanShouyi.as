package com.mxw.uifl.biguan
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.events.BiGuanWindowEvent;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class LingquBiguanShouyi extends MWindow
   {
      
      private var _useDouble:Boolean;
      
      private var background3:Sprite;
      
      private var danbeiBtn:MButton3;
      
      private var _experience:TextField;
      
      private var handler:Function;
      
      private var shuangbeiBtn:MButton3;
      
      private var _zhenQiBg:Sprite;
      
      private var hintTf:TextField;
      
      private var shouyiTf:MLabel;
      
      private var _zhenQiLabel:MLabel;
      
      private var _experienceLabel:MLabel;
      
      private var _experienceBg:Sprite;
      
      private var _zhenQi:TextField;
      
      private var buyBtn:MButton3;
      
      private var cellBackground:DisplayObject;
      
      private var iocnContaier:ItemWindowCell;
      
      public function LingquBiguanShouyi()
      {
         super();
         this.init();
      }
      
      private function danbei_lingqu(param1:MouseEvent) : void
      {
         this.drawShouyi(false);
      }
      
      private function isBagExisItem() : Boolean
      {
         if(API.dataCenter.isBagExistItem(StringTool.get_FuZhuWuPin_id_BGF()) > 0)
         {
            return true;
         }
         return false;
      }
      
      private function setPic() : void
      {
         var _loc1_:ItemData = ItemFactory.createSingleItem(StringTool.get_FuZhuWuPin_id_BGF());
         this.iocnContaier.setCellValue(_loc1_);
         this.updateIconContainer();
      }
      
      private function shuangbei_lingqu(param1:MouseEvent) : void
      {
         this.drawShouyi(true);
      }
      
      private function init() : void
      {
         this.newBackground();
         title = CN.LINGQU_SHOUYI_TITLE;
         this.iocnContaier = new ItemWindowCell();
         this.iocnContaier.x = 21;
         this.iocnContaier.y = 94;
         addChild(this.iocnContaier);
         this._experienceBg = new MTextInput_background();
         this._experienceBg.x = 172;
         this._experienceBg.y = 125;
         this._experienceBg.width = 68;
         this._experienceBg.height = 21;
         addChild(this._experienceBg);
         this._zhenQiBg = new MTextInput_background();
         this._zhenQiBg.x = 172;
         this._zhenQiBg.y = 152;
         this._zhenQiBg.width = 68;
         this._zhenQiBg.height = 21;
         addChild(this._zhenQiBg);
         this._experienceLabel = BaseUtil.getLabel(CN.LINGQU_SHOUYI_EXPERIENCE,16777215);
         this.setMLabel(this._experienceLabel,83,123,85,18);
         this._experience = new TextField();
         this._experience.width = this._experienceBg.width;
         this._experience.height = 18;
         this._experience.x = this._experienceBg.x;
         this._experience.y = this._experienceBg.y + 2;
         this._experience.mouseEnabled = this._experience.selectable = false;
         addChild(this._experience);
         this._zhenQiLabel = BaseUtil.getLabel(CN.LINGQU_SHOUYI_ZHENQI,16777215);
         this.setMLabel(this._zhenQiLabel,83,151,85,18);
         this._zhenQi = new TextField();
         this._zhenQi.width = this._experience.width;
         this._zhenQi.height = 18;
         this._zhenQi.x = this._experience.x + 2;
         this._zhenQi.y = 154;
         this._zhenQi.mouseEnabled = this._zhenQi.selectable = false;
         addChild(this._zhenQi);
         this._experience.textColor = this._zhenQi.textColor = 16777215;
         this._experience.filters = this._zhenQi.filters = BaseUtil.getGlowFilter();
         this.buyBtn = new MButtonF();
         this.buyBtn.x = 22;
         this.buyBtn.y = 143;
         this.buyBtn.text = CN.SHOP_BUY;
         this.buyBtn.isScale9Grid = false;
         this.buyBtn.width = UIConfig.btn_width_two;
         addChild(this.buyBtn);
         this.danbeiBtn = new MButtonF();
         this.danbeiBtn.x = 35;
         this.danbeiBtn.y = 189;
         this.danbeiBtn.text = CN.BIGUAN_DANBEI_LINGQU;
         this.danbeiBtn.isScale9Grid = false;
         this.danbeiBtn.width = UIConfig.btn_width_four;
         addChild(this.danbeiBtn);
         this.shuangbeiBtn = new MButtonF();
         this.shuangbeiBtn.x = 163;
         this.shuangbeiBtn.y = 189;
         this.shuangbeiBtn.width = UIConfig.btn_width_four;
         this.shuangbeiBtn.text = CN.BIGUAN_SHUANGBEI_LINGQU;
         this.shuangbeiBtn.isScale9Grid = false;
         addChild(this.shuangbeiBtn);
         this.danbeiBtn.x = 35;
         this.shuangbeiBtn.x = this.cellBackground.x + this.cellBackground.width - this.shuangbeiBtn.width - 29;
         this.shuangbeiBtn.y = this.danbeiBtn.y;
         this.shouyiTf = BaseUtil.getLabel(CN.LINGQU_SHOUYI_RUXIA,2003199);
         this.setMLabel(this.shouyiTf,119,92,127,18);
         var _loc1_:Box = new Box();
         _loc1_.x = 13;
         _loc1_.y = 47;
         _loc1_.setSize(242,40);
         addChild(_loc1_);
         this.hintTf = new TextField();
         this.hintTf.wordWrap = true;
         this.hintTf.multiline = true;
         this.hintTf.htmlText = CN.BIGUAN_SHOUYI;
         this.hintTf.selectable = false;
         this.hintTf.mouseEnabled = false;
         this.hintTf.width = 242;
         this.hintTf.height = this.hintTf.textHeight + 6;
         this.hintTf.filters = BaseUtil.getGlowFilter();
         _loc1_.addContentChild(this.hintTf);
         this.buyBtn.addEventListener(MouseEvent.CLICK,this.onClickBuyBtn);
         this.danbeiBtn.addEventListener(MouseEvent.CLICK,this.danbei_lingqu);
         this.shuangbeiBtn.addEventListener(MouseEvent.CLICK,this.shuangbei_lingqu);
      }
      
      private function setMLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      public function updateIconContainer() : void
      {
         if(this.iocnContaier)
         {
            this.iocnContaier.setFilters(this.isBagExisItem());
            this.iocnContaier.setDataCount(API.dataCenter.isBagExistItem(StringTool.get_FuZhuWuPin_id_BGF()));
         }
      }
      
      private function drawShouyi(param1:Boolean) : void
      {
         var _loc2_:BiGuanWindowEvent = new BiGuanWindowEvent(BiGuanWindowEvent.BIGUAN_GAIN_LINGQU);
         _loc2_.useDouble = param1;
         if(param1)
         {
            if(!this.isBagExisItem())
            {
               MDialog.showMessageDialog(CN.LINGQU_SHOUYI_SORRY_XIUXINGFU,stage);
               return;
            }
         }
         EventManager.dispatchEvent(_loc2_);
         onCloseBtnClick(null);
         API.ui.content.biGuanWindow.onCloseBtnClick(null);
         this._experience.text = "0";
         this._zhenQi.text = "0";
      }
      
      public function setData(param1:int, param2:int) : void
      {
         this._experience.text = "" + param1;
         this._zhenQi.text = "" + param2;
         this.setPic();
      }
      
      private function newBackground() : void
      {
         background = new MWindow_background();
         background.width = 267;
         background.height = 218;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.cellBackground = new MYellow_background();
         this.cellBackground.x = 6;
         this.cellBackground.y = 39;
         this.cellBackground.width = background.width - 12;
         this.cellBackground.height = 146;
         addChild(this.cellBackground);
         this.background3 = new MPane_background();
         this.background3.x = 11;
         this.background3.y = 85;
         this.background3.width = this.cellBackground.width - 10;
         this.background3.height = 94;
         addChild(this.background3);
      }
      
      private function onClickBuyBtn(param1:MouseEvent) : void
      {
         var _loc2_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO);
         _loc2_.id = StringTool.get_FuZhuWuPin_id_BGF();
         EventManager.dispatchEvent(_loc2_);
      }
   }
}

