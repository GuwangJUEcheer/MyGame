package com.mxw.uifl.controls.renJu
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class RenJuDuiHuanWindow extends UIWindow
   {
      
      private static const RENJU_DEBRIS_IDS:Array = [16000278,16000279,16000280,16000281,16000282,16000283];
      
      private var duiHuanBtn:MButton3;
      
      private var suiPianArr:Array;
      
      private var renJuCell:ItemCaiLiaoBox;
      
      private var renJuItemId:int = 65000001;
      
      public function RenJuDuiHuanWindow()
      {
         super(420,250,true);
      }
      
      override protected function createChildren() : void
      {
         title = "忍具兑换";
         this.initUI();
      }
      
      private function initUI() : void
      {
         var _loc1_:Sprite = new MPane_background();
         _loc1_.width = _contentBg.width - 2 * UIConfig.BORDER_GAP;
         _loc1_.height = _contentBg.height - 9;
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(_loc1_);
         this.renJuCell = new ItemCaiLiaoBox(false);
         this.renJuCell.setPosition(18,25 + UIConfig.BORDER_GAP);
         this.renJuCell.label.text = "";
         this.renJuCell.itemCell.nameField.text = "忍具";
         _loc1_.addChild(this.renJuCell);
         var _loc2_:TextArea2 = new TextArea2();
         _loc2_.hasGlow = true;
         _loc2_.paddingH = 8;
         _loc2_.leading = 4;
         _loc2_.setSize(325,80);
         _loc2_.setPosition(60 + UIConfig.BORDER_GAP,20 + UIConfig.BORDER_GAP);
         _loc2_.htmlText = this.getDescText();
         _loc1_.addChild(_loc2_);
         this.suiPianArr = [];
         var _loc3_:Array = this.getDebrisIds();
         var _loc4_:int = 50;
         var _loc5_:uint = 0;
         var _loc6_:ItemCaiLiaoBox = null;
         while(_loc5_ < _loc3_.length)
         {
            _loc6_ = new ItemCaiLiaoBox(false);
            _loc6_.width = 40;
            _loc6_.label.text = "";
            _loc6_.itemCell.nameField.text = "碎片" + (_loc5_ + 1);
            _loc6_.setPosition(_loc4_,90);
            _loc1_.addChild(_loc6_);
            _loc4_ += 50;
            this.suiPianArr.push(_loc6_);
            _loc5_++;
         }
         this.duiHuanBtn = new MButtonF();
         this.duiHuanBtn.width = UIConfig.btn_width_four;
         this.duiHuanBtn.text = LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_BTN_TEXT");
         this.duiHuanBtn.x = (_loc1_.width - this.duiHuanBtn.width) / 2;
         this.duiHuanBtn.y = _height - this.duiHuanBtn.height - UIConfig.BORDER_GAP;
         addChild(this.duiHuanBtn);
         this.duiHuanBtn.addEventListener(MouseEvent.CLICK,this.duiHuanHandler);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.duiHuanBtn.removeEventListener(MouseEvent.CLICK,this.duiHuanHandler);
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
         super.onCloseBtnClick(param1);
      }
      
      override protected function onDatReady() : void
      {
         this.showInfo();
         this.validateItem();
      }
      
      private function getDebrisIds() : Array
      {
         return RENJU_DEBRIS_IDS.concat();
      }
      
      private function getDescText() : String
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.String_,"RenJu");
         var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,[this.renJuItemId.toString()]);
         if(Boolean(_loc2_) && _loc2_.hasOwnProperty("desc"))
         {
            return _loc2_.desc;
         }
         return "<font color=\"#00ff00\">集齐全部忍具碎片后，可在此兑换忍具。</font>";
      }
      
      public function showInfo() : void
      {
         var _loc1_:Array = this.getDebrisIds();
         var _loc2_:uint = 0;
         this.renJuCell.itemCell.itemData = ItemFactory.createSingleItem(this.renJuItemId);
         this.renJuCell.label.text = "";
         while(_loc2_ < _loc1_.length && _loc2_ < this.suiPianArr.length)
         {
            ItemCaiLiaoBox(this.suiPianArr[_loc2_]).itemCell.itemData = ItemFactory.createSingleItem(int(_loc1_[_loc2_]));
            ItemCaiLiaoBox(this.suiPianArr[_loc2_]).label.text = "";
            _loc2_++;
         }
      }
      
      private function validateItem() : void
      {
         var _loc1_:Array = this.getDebrisIds();
         var _loc2_:int = 0;
         var _loc3_:uint = 0;
         while(_loc3_ < _loc1_.length && _loc3_ < this.suiPianArr.length)
         {
            _loc2_ = int(API.dataCenter.isBagExistItem(_loc1_[_loc3_]));
            this.suiPianArr[_loc3_].itemCell.label = _loc2_ + "";
            if(_loc2_ < 1)
            {
               this.suiPianArr[_loc3_].applyGrayFilter();
            }
            else
            {
               this.suiPianArr[_loc3_].applyGrayFilter(false);
            }
            _loc3_++;
         }
      }
      
      private function canDuiHuan() : Boolean
      {
         var _loc1_:Array = this.getDebrisIds();
         var _loc2_:uint = 0;
         while(_loc2_ < _loc1_.length)
         {
            if(int(API.dataCenter.isBagExistItem(_loc1_[_loc2_])) < 1)
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      private function duiHuanHandler(param1:MouseEvent) : void
      {
         if(this.canDuiHuan())
         {
            API.client.requestRenJuHeCheng();
            API.ui.content.setDOShow(UIConfig.RENJU_DUIHUAN_WINDOW,false);
         }
      }
      
      private function onItemDataChanged(param1:Event) : void
      {
         this.validateItem();
      }
   }
}

