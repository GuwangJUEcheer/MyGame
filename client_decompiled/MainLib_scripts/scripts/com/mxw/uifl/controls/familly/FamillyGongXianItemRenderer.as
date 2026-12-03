package com.mxw.uifl.controls.familly
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   
   public class FamillyGongXianItemRenderer extends CommonItemRenderer
   {
      
      private var _zhiWuLabel:MLabel;
      
      private var _zhouGongXianLabel:MLabel;
      
      private var _zhouMoneyLabel:MLabel;
      
      private var _zhouShujiLabel:MLabel;
      
      private var _nameLabel:MLabel;
      
      private var _levelLabel:MLabel;
      
      private var _moneyLabel:MLabel;
      
      private var _gongXianLabel:MLabel;
      
      private var _zhuZhangLingLabel:MLabel;
      
      public function FamillyGongXianItemRenderer()
      {
         super(550,23);
      }
      
      override public function set data(param1:Object) : void
      {
         super.data = param1;
         this._nameLabel.text = _data.name;
         this._levelLabel.text = _data.level + "";
         this._zhiWuLabel.htmlText = FamillyManager.getInstance().getRankName(_data.rank);
         this._levelLabel.text = _data.level + "";
         var _loc2_:Array = _data.contri.items;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc3_ += _loc2_[_loc4_].count;
            _loc4_++;
         }
         _data.shujiCount = _loc3_;
         this._zhuZhangLingLabel.text = _loc3_ + "";
         this._moneyLabel.text = _data.contri.money + "";
         this._gongXianLabel.text = _data.contriValue + "";
         var _loc5_:Array = _data.weeklyContri.items;
         var _loc6_:int = 0;
         _loc4_ = 0;
         while(_loc4_ < _loc5_.length)
         {
            _loc6_ += _loc5_[_loc4_].count;
            _loc4_++;
         }
         _data.weeklyShujiCount = _loc6_;
         this._zhouShujiLabel.text = _loc6_ + "";
         this._zhouMoneyLabel.text = _data.weeklyContri.money + "";
         if(_data.hasOwnProperty("weeklyContriValue"))
         {
            this._zhouGongXianLabel.text = _data.weeklyContriValue + "";
         }
         else
         {
            this._zhouGongXianLabel.text = "0";
         }
      }
      
      override protected function createItem() : void
      {
         super.createItem();
         var _loc1_:Number = 0;
         var _loc2_:Number = 70;
         this._nameLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_BLUE);
         _loc1_ += _loc2_;
         _loc2_ = 45;
         this._levelLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 66;
         this._zhiWuLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 66;
         this._zhuZhangLingLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 66;
         this._moneyLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         this._moneyLabel.enableScrollText = false;
         this._moneyLabel.showTip = true;
         _loc1_ += _loc2_;
         _loc2_ = 58;
         this._gongXianLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 66;
         this._zhouShujiLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 66;
         this._zhouMoneyLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 50;
         this._zhouGongXianLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
      }
   }
}

