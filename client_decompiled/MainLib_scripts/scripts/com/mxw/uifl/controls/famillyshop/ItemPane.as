package com.mxw.uifl.controls.famillyshop
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormatAlign;
   
   public class ItemPane extends Sprite
   {
      
      private var rewardTxt:MLabel;
      
      private var _height:Number = 101.4;
      
      private var _width:Number = 176.8;
      
      private var iconImg:MovieClip;
      
      private var _price:int = 0;
      
      private var _buyBtn:MButton3;
      
      private var itemIcon:ItemWindowCell;
      
      private var background:Sprite;
      
      private var titleTxt:MLabel;
      
      private var _id:int = 0;
      
      private var hLine:LineHPicF;
      
      public function ItemPane()
      {
         super();
         this.initView();
      }
      
      private function onBuyBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         if(this._id > 0 && FamillyManager.getInstance().gongXianLeafValue >= this._price)
         {
            _loc2_ = LangUtil.get("FAMILLYSHOP_SURE_BUY_GONGZHI_TIP");
            _loc2_ = CN.replaceString(_loc2_,this._price);
            MDialog.showMessageDialog(_loc2_,PopUpMananger.stage,this.__sureBuy,true,MDialog.OK | MDialog.CANCEL);
         }
         else if(FamillyManager.getInstance().gongXianLeafValue < this._price)
         {
            API.ui.addNotice(LangUtil.get("SORRY_DEFICIENCY_FAMILLY_GONGXIAN"));
         }
      }
      
      public function removeEvtListener() : void
      {
         if(this._buyBtn.hasEventListener(MouseEvent.CLICK))
         {
            this._buyBtn.removeEventListener(MouseEvent.CLICK,this.onBuyBtnClick);
         }
      }
      
      private function __sureBuy(param1:int) : void
      {
         if(param1 == MDialog.OK)
         {
            FamillyShopManager.getInstance().onBuy(this._id);
         }
      }
      
      private function initView() : void
      {
         this.background = new MPane_background();
         this.background.width = this._width;
         this.background.height = this._height;
         addChild(this.background);
         this.titleTxt = new MLabel();
         this.titleTxt.fontSize = 12;
         this.titleTxt.bold = true;
         this.titleTxt.color = UIConfig.UI_ORANGE;
         this.titleTxt.align = TextFormatAlign.CENTER;
         this.titleTxt.width = this.background.width - 2 * UIConfig.CONTENT_GAP;
         this.titleTxt.x = UIConfig.CONTENT_GAP;
         this.titleTxt.y = 3;
         this.titleTxt.adjustContent = false;
         this.background.addChild(this.titleTxt);
         this.hLine = new LineHPicF();
         this.hLine.width = this.background.width - 10;
         this.hLine.x = 5;
         this.hLine.y = 23;
         this.background.addChild(this.hLine);
         this.rewardTxt = BaseUtil.getLabel("",16777215,true);
         this.rewardTxt.align = TextFormatAlign.LEFT;
         this.rewardTxt.x = 68;
         this.rewardTxt.y = 36;
         this.rewardTxt.width = 75;
         this.rewardTxt.height = 20;
         this.rewardTxt.adjustContent = false;
         this.rewardTxt.text = LangUtil.get("FAMILLYSHOP_PRICE") + "8888";
         this.background.addChild(this.rewardTxt);
         this.itemIcon = new ItemWindowCell();
         this.itemIcon.x = 18;
         this.itemIcon.y = 40;
         this.background.addChild(this.itemIcon);
         this.iconImg = new UISwfMovieClipAgent("UISwf_FamillyShop_ShopIcon",true).mcIgnoreLoading;
         this.background.addChild(this.iconImg);
         this.iconImg.x = 143;
         this.iconImg.y = 37;
         this._buyBtn = new MButtonF();
         this._buyBtn.x = 68;
         this._buyBtn.y = 60;
         this._buyBtn.text = LangUtil.get("SHOP_BUY");
         this._buyBtn.addEventListener(MouseEvent.CLICK,this.onBuyBtnClick);
         this.background.addChild(this._buyBtn);
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:ItemData = null;
         if(param1.hasOwnProperty("itemId"))
         {
            this._id = param1.itemId;
            _loc2_ = ItemFactory.createSingleItem(param1.itemId);
            this.titleTxt.text = _loc2_.name;
            if(param1.hasOwnProperty("count"))
            {
               _loc2_.count = param1.count;
            }
            _loc2_.canTrade = false;
            this.itemIcon.setCellValue(_loc2_);
         }
         if(param1.hasOwnProperty("price"))
         {
            this._price = param1.price;
            this.rewardTxt.text = LangUtil.get("FAMILLYSHOP_PRICE") + param1.price;
         }
      }
   }
}

