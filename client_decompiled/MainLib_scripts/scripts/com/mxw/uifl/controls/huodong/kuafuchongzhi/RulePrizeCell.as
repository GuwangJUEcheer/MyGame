package com.mxw.uifl.controls.huodong.kuafuchongzhi
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.kuafucharge.ItemInfo;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.controls.prize.PrizeItemCell;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   
   public class RulePrizeCell extends Sprite
   {
      
      private var _rank:Sprite;
      
      private var _rankTf:MGlowLabel;
      
      private var _cells:Array;
      
      private var _hLine:Sprite;
      
      public function RulePrizeCell()
      {
         super();
         this._hLine = new LineHPicF();
         this._hLine.width = 577;
         addChild(this._hLine);
      }
      
      private function getRank(param1:int) : Sprite
      {
         var _loc6_:Class = null;
         var _loc7_:Sprite = null;
         var _loc2_:Sprite = new Sprite();
         var _loc3_:String = String(param1);
         var _loc4_:Array = _loc3_.split("");
         var _loc5_:uint = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc6_ = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_" + _loc4_[_loc5_]) as Class;
            _loc7_ = new _loc6_() as Sprite;
            _loc2_.addChild(_loc7_);
            _loc7_.x = _loc5_ * _loc7_.width;
            _loc5_++;
         }
         return _loc2_;
      }
      
      public function destroy() : void
      {
         var _loc1_:PrizeItemCell = null;
         for each(_loc1_ in this._cells)
         {
            _loc1_.removeData();
         }
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function updateView(param1:RulePrizeInfo) : void
      {
         var _loc3_:Class = null;
         if(Boolean(this._rank) && Boolean(this._rank.parent))
         {
            removeChild(this._rank);
         }
         if(Boolean(int(param1.rank)) && int(param1.rank) <= 10)
         {
            if(int(param1.rank) <= 3)
            {
               _loc3_ = ApplicationDomain.currentDomain.getDefinition("UISwf_KuaFuCharge_rank" + param1.rank.toString()) as Class;
               this._rank = new _loc3_() as Sprite;
               this._rank.y = this._hLine.y + 5;
            }
            else
            {
               this._rank = this.getRank(int(param1.rank));
               this._rank.y = this._hLine.y + 10;
            }
            this._rank.x = (80 - this._rank.width) / 2;
            addChild(this._rank);
         }
         else
         {
            this._rankTf = new MGlowLabel();
            this._rankTf.adjustContent = false;
            this._rankTf.setSize(80,25);
            this._rankTf.align = "center";
            this._rankTf.color = UIConfig.UI_WHITE;
            this._rankTf.text = param1.rank;
            this._rankTf.setPosition(0,(50 - this._rankTf.height) / 2);
            addChild(this._rankTf);
         }
         var _loc2_:Array = param1.prizes.concat(param1.zdPrizes);
         this.showItemView(_loc2_);
      }
      
      private function showItemView(param1:Array) : void
      {
         var _loc3_:ItemInfo = null;
         var _loc4_:ItemData = null;
         var _loc5_:PrizeItemCell = null;
         this._cells = [];
         var _loc2_:uint = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_];
            _loc4_ = ItemFactory.createSingleItem(_loc3_.itemid);
            _loc4_.count = _loc3_.count;
            _loc4_.canTrade = false;
            _loc5_ = new PrizeItemCell();
            if(_loc2_ > param1.length - 3)
            {
               _loc5_.x = 100 + (_loc5_.width + 1) * _loc2_;
            }
            else
            {
               _loc5_.x = 80 + (_loc5_.width + 1) * _loc2_;
            }
            _loc5_.y = this._hLine.y + 5;
            _loc5_.setCellValue(_loc4_);
            addChild(_loc5_);
            _loc5_.setPic();
            this._cells.push(_loc5_);
            _loc2_++;
         }
      }
   }
}

