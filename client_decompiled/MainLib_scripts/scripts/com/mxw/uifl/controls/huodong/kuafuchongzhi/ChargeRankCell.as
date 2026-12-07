package com.mxw.uifl.controls.huodong.kuafuchongzhi
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.kuafucharge.ChargeRankInfo;
   import com.mxw.data.kuafucharge.ItemInfo;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.controls.prize.PrizeItemCell;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   
   public class ChargeRankCell extends Sprite
   {
      
      private var _jifenLabel:MGlowLabel;
      
      private var _nameLabel:MGlowLabel;
      
      private var _rank:Sprite;
      
      private var _serverLabel:MGlowLabel;
      
      private var _cells:Array;
      
      private var _hLine:Sprite;
      
      public function ChargeRankCell()
      {
         super();
         this.initUI();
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
      
      public function updateView(param1:ChargeRankInfo) : void
      {
         var _loc2_:Class = null;
         if(Boolean(this._rank) && Boolean(this._rank.parent))
         {
            removeChild(this._rank);
         }
         if(int(param1.rank) <= 3)
         {
            _loc2_ = ApplicationDomain.currentDomain.getDefinition("UISwf_KuaFuCharge_rank" + param1.rank.toString()) as Class;
            this._rank = new _loc2_() as Sprite;
            this._rank.y = this._hLine.y + 5;
         }
         else
         {
            this._rank = this.getRank(param1.rank);
            this._rank.y = this._hLine.y + 10;
         }
         this._rank.x = (80 - this._rank.width) / 2;
         addChild(this._rank);
         this._jifenLabel.text = param1.jifen.toString();
         this._nameLabel.text = param1.name;
         this._serverLabel.text = param1.server;
         this.showItemView(param1.prizes);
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
            _loc5_.x = this._serverLabel.x + this._serverLabel.width + (_loc5_.width + 5) * _loc2_ + 10;
            _loc5_.y = this._hLine.y + 5;
            _loc5_.setCellValue(_loc4_);
            addChild(_loc5_);
            _loc5_.setPic();
            this._cells.push(_loc5_);
            _loc2_++;
         }
      }
      
      private function initUI() : void
      {
         this._hLine = new LineHPicF();
         this._hLine.width = 800;
         addChild(this._hLine);
         var _loc1_:int = this._hLine.y + 15;
         this._jifenLabel = new MGlowLabel();
         this._jifenLabel.adjustContent = false;
         this._jifenLabel.setSize(80,25);
         this._jifenLabel.setPosition(80,_loc1_);
         this._jifenLabel.align = "center";
         this._jifenLabel.color = UIConfig.UI_WHITE;
         addChild(this._jifenLabel);
         this._nameLabel = new MGlowLabel();
         this._nameLabel.adjustContent = false;
         this._nameLabel.setSize(110,25);
         this._nameLabel.setPosition(this._jifenLabel.x + this._jifenLabel.width,_loc1_);
         this._nameLabel.align = "center";
         this._nameLabel.color = UIConfig.UI_WHITE;
         addChild(this._nameLabel);
         this._serverLabel = new MGlowLabel();
         this._serverLabel.adjustContent = false;
         this._serverLabel.setSize(110,25);
         this._serverLabel.setPosition(this._nameLabel.x + this._nameLabel.width,_loc1_);
         this._serverLabel.align = "center";
         this._serverLabel.color = UIConfig.UI_GREEN;
         addChild(this._serverLabel);
      }
   }
}

