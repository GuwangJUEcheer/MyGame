package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import fl.data.DataProvider;
   import flash.events.MouseEvent;
   
   public class QuickSaleWindow extends UIWindow
   {
      
      private static const SELL_TARGET_EQUIP:int = 1;
      
      private static const SELL_TARGET_CANJUAN:int = 2;
      
      private static const SELL_TARGET_YULIAN:int = 4;
      
      private var _colorComb:MComboBox;
      
      private var _starComb:MComboBox;
      
      private var _levelCombArr:Array;
      
      private var _levelArr:Array = [20,40,60,80,100,120,140,160,180];
      
      private var _colorArr:Array = [1,2,3,4];
      
      private var _OKBtn:MButtonF;
      
      private var _colorCombArr:Array;
      
      private var _levelComb:MComboBox;
      
      private var _tipText:TextArea2;
      
      private var _starCombArr:Array;
      
      private var _starArr:Array = [3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20];
      
      private var _cancleBtn:MButtonF;
      
      private var _sellCanJuanCheckBox:MCheckBox;
      
      private var _sellYuLianCheckBox:MCheckBox;
      
      public function QuickSaleWindow()
      {
         super(410,300,true);
      }
      
      private function OKBtnClickHandler(param1:MouseEvent) : void
      {
         var _loc2_:int = int(this._levelArr[this._levelComb.selectedIndex]);
         var _loc3_:int = int(this._starArr[this._starComb.selectedIndex]);
         var _loc4_:int = int(this._colorArr[this._colorComb.selectedIndex]);
         var _loc5_:int = SELL_TARGET_EQUIP;
         if(this._sellCanJuanCheckBox && this._sellCanJuanCheckBox.selected)
         {
            _loc5_ |= SELL_TARGET_CANJUAN;
         }
         if(this._sellYuLianCheckBox && this._sellYuLianCheckBox.selected)
         {
            _loc5_ |= SELL_TARGET_YULIAN;
         }
         API.client.requestOnekeySellEquips(_loc2_,_loc3_,_loc4_,_loc5_);
         this.onCloseBtnClick(null);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.removeListeners();
         if(parent)
         {
            PopUpMananger.removeWindow(this);
         }
         if(isDestroy)
         {
            while(numChildren > 0)
            {
               removeChildAt(0);
            }
            API.ui.content.destroyUIWindow(windowName);
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("SHOP_QUICKSALE_TITTLE");
         this._tipText = new TextArea2(UIConfig.UI_WHITE);
         this._tipText.hasGlow = true;
         this._tipText.setSize(390,185);
         this._tipText.setPosition(10,40);
         this._tipText.htmlText = LangUtil.get("SHOP_QUICKSALE_TIPS").replace("2.强化+7以上的装备不会被出售。","2.强化星级高于所选星级的装备不会被出售(最高 20 星)。");
         addChild(this._tipText);
         var _loc1_:String = LangUtil.get("SHOP_QUICKSALE_LEVELARR");
         this._levelCombArr = _loc1_.split(",");
         this._levelComb = this.createComboBox(90,null);
         this._levelComb.dataProvider = new DataProvider(this._levelCombArr);
         var _loc2_:String = LangUtil.get("SHOP_QUICKSALE_STARARR");
         this._starCombArr = [];
         var _loc9_:int = 0;
         while(_loc9_ < this._starArr.length)
         {
            this._starCombArr.push(this._starArr[_loc9_] + "星及以下");
            _loc9_++;
         }
         this._starComb = this.createComboBox(90,null);
         this._starComb.dataProvider = new DataProvider(this._starCombArr);
         var _loc3_:String = LangUtil.get("SHOP_QUICKSALE_COLORARR");
         this._colorCombArr = _loc3_.split(",");
         this._colorComb = this.createComboBox(90,null);
         this._colorComb.dataProvider = new DataProvider(this._colorCombArr);
         this._levelComb.x = 15;
         this._starComb.x = this._levelComb.x + this._levelComb.width + 5;
         this._colorComb.x = this._starComb.x + this._starComb.width + 5;
         this._levelComb.y = this._starComb.y = this._colorComb.y = 175;
         this._sellCanJuanCheckBox = this.createCheckBox("一键出售残卷(排除奥义忍术残卷)",15,215,360);
         this._sellYuLianCheckBox = this.createCheckBox("一键出售玉链(排除紫色品质玉链)",15,242,360);
         this._OKBtn = new MButtonF();
         this._OKBtn.width = UIConfig.btn_width_four;
         this._OKBtn.text = CN.COMMON_OK;
         this._OKBtn.x = 90;
         this._OKBtn.y = _height - this._OKBtn.height - UIConfig.BORDER_GAP;
         addChild(this._OKBtn);
         this._OKBtn.addEventListener(MouseEvent.CLICK,this.OKBtnClickHandler,false,0,true);
         this._cancleBtn = new MButtonF();
         this._cancleBtn.width = UIConfig.btn_width_four;
         this._cancleBtn.text = CN.COMMON_CANCEL;
         this._cancleBtn.y = this._OKBtn.y;
         this._cancleBtn.x = 230;
         addChild(this._cancleBtn);
         this._cancleBtn.addEventListener(MouseEvent.CLICK,this.cancleBtnClickHandler,false,0,true);
      }
      
      private function cancleBtnClickHandler(param1:MouseEvent) : void
      {
         this.onCloseBtnClick(null);
      }
      
      private function createComboBox(param1:int, param2:Array) : MComboBox
      {
         var _loc3_:MComboBox = new MComboBox();
         _loc3_.width = param1;
         if(param2)
         {
            _loc3_.dataProvider = new DataProvider(param2);
         }
         addChild(_loc3_);
         return _loc3_;
      }
      
      private function createCheckBox(param1:String, param2:Number, param3:Number, param4:Number) : MCheckBox
      {
         var _loc5_:MCheckBox = new MCheckBoxF();
         _loc5_.text = param1;
         _loc5_.textColor = UIConfig.UI_WHITE;
         _loc5_.upTextColor = UIConfig.UI_WHITE;
         _loc5_.x = param2;
         _loc5_.y = param3;
         _loc5_.width = param4;
         addChild(_loc5_);
         return _loc5_;
      }
      
      private function removeListeners() : void
      {
         this._cancleBtn.removeEventListener(MouseEvent.CLICK,this.cancleBtnClickHandler);
         this._OKBtn.removeEventListener(MouseEvent.CLICK,this.OKBtnClickHandler);
      }
   }
}

